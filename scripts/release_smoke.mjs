// Local disposable checkout only. Run from the workspace root after seeding.
// Uses Chrome's debugging pipe, never opens a debugging port or prints tokens.
import assert from "node:assert/strict";
import { spawn, execFileSync } from "node:child_process";
import {
  readFileSync,
  writeFileSync,
  mkdtempSync,
  existsSync,
  realpathSync,
} from "node:fs";
import { setTimeout as sleep } from "node:timers/promises";
import { createServer } from "node:http";
import { extname, resolve } from "node:path";

const db = realpathSync("stockroom_server/.serverpod/development/pgdata");
assert(process.argv.includes("--isolated") && db.startsWith("/tmp/"));
const sql = (query) =>
  execFileSync(
    "psql",
    [
      "-XAtw",
      "-h",
      resolve("stockroom_server/.serverpod/development/run"),
      "-U",
      "postgres",
      "-p",
      "5432",
      "-d",
      "stockroom",
      "-c",
      query,
    ],
    { encoding: "utf8" },
  ).trim();
assert.equal(sql("show data_directory"), db);
assert.equal(sql("select count(*) from membership"), "2");
const restart = process.argv.includes("--check-restart");
const counts = sql(
  "select (select count(*) from product),(select count(*) from sale),(select count(*) from stock_movement)",
);
assert.equal(
  counts,
  restart ? "22|1|3" : "20|0|0",
  "Use only the isolated QA fixture",
);
const out = mkdtempSync("/tmp/stockroom-qa-");
console.log("Private captures:", out);
const root = realpathSync("stockroom_flutter/build/web");
const server = createServer((req, res) => {
  const path = resolve(
    root,
    "." +
      new URL(req.url, "http://localhost").pathname.replace(
        /^\/$/,
        "/index.html",
      ),
  );
  if (
    !path.startsWith(root + "/") ||
    !existsSync(path) ||
    !realpathSync(path).startsWith(root + "/")
  ) {
    res.writeHead(404);
    res.end();
    return;
  }
  res.setHeader(
    "Content-Type",
    {
      ".html": "text/html",
      ".js": "text/javascript",
      ".wasm": "application/wasm",
      ".json": "application/json",
    }[extname(path)] || "application/octet-stream",
  );
  res.end(readFileSync(path));
});
await new Promise((ok, fail) =>
  server.on("error", fail).listen(8181, "127.0.0.1", ok),
);
const chrome = spawn(
  process.env.CHROME_EXECUTABLE || "google-chrome-stable",
  [
    "--headless",
    "--no-first-run",
    "--disable-background-networking",
    "--remote-debugging-pipe",
    "--user-data-dir=" + out + "/profile",
    "--window-size=1440,900",
    "about:blank",
  ],
  { stdio: ["ignore", "ignore", "ignore", "pipe", "pipe"] },
);
let authorization;
let serial = 0,
  sid,
  buf = "",
  drop;
const tasks = new Map();
function call(method, params = {}) {
  return new Promise((ok, fail) => {
    tasks.set(++serial, { ok, fail, method });
    chrome.stdio[3].write(
      JSON.stringify({ id: serial, method, params, sessionId: sid }) + "\0",
    );
  });
}
chrome.stdio[4].setEncoding("utf8").on("data", (data) => {
  buf += data;
  while (buf.includes("\0")) {
    const i = buf.indexOf("\0"),
      m = JSON.parse(buf.slice(0, i));
    buf = buf.slice(i + 1);
    if (m.method === "Network.requestWillBeSent") {
      const { url, headers } = m.params.request;
      if (
        url === "http://localhost:8080/session/me" &&
        (headers.Authorization || headers.authorization)
      ) {
        authorization = headers.Authorization || headers.authorization;
      }
    }
    if (m.method === "Fetch.requestPaused") {
      const p = m.params;
      const lost =
        drop && p.request.method === "POST" && p.responseStatusCode === 200;
      if (lost) drop = false;
      void call(
        lost ? "Fetch.failRequest" : "Fetch.continueRequest",
        lost
          ? { requestId: p.requestId, errorReason: "Failed" }
          : { requestId: p.requestId },
      );
    }
    if (m.id) {
      const t = tasks.get(m.id);
      tasks.delete(m.id);
      if (m.error) t.fail(Error(t.method));
      else t.ok(m.result);
    }
  }
});
async function run(expression) {
  const r = await call("Runtime.evaluate", {
    expression,
    returnByValue: true,
    awaitPromise: true,
  });
  if (r.exceptionDetails) throw Error("Browser evaluation failed");
  return r.result.value;
}
async function wait(s) {
  for (let i = 0; i < 75; i++) {
    if (
      await run("document.body.innerText.includes(" + JSON.stringify(s) + ")")
    )
      return;
    await sleep(200);
  }
  throw Error("Missing: " + s);
}
async function click(label) {
  const pos = await run(`(()=>{
  const e=Array.from(document.querySelectorAll('flt-semantics,input,textarea')).reverse()
    .find(x=>x.innerText?.startsWith(${JSON.stringify(label + " ")}) || x.innerText===${JSON.stringify(label)} || x.getAttribute('aria-label')?.startsWith(${JSON.stringify(label)}));
  if(!e)return null;
  const b=e.getBoundingClientRect();return [b.x+b.width/2,b.y+b.height/2];
 })()`);
  assert(pos, "Missing control " + label);
  const [x, y] = pos;
  for (const type of ["mousePressed", "mouseReleased"]) {
    await call("Input.dispatchMouseEvent", {
      type,
      x,
      y,
      button: "left",
      clickCount: 1,
    });
  }
  await sleep(450);
}
async function load() {
  await call("Page.navigate", { url: "http://localhost:8181/" });
  await sleep(1600);
  for (let i = 0; i < 60; i++) {
    if (await run("!!document.querySelector('flt-semantics-placeholder')"))
      break;
    await sleep(200);
  }
  await run("document.querySelector('flt-semantics-placeholder')?.click()");
  await sleep(900);
}
const pass = JSON.parse(readFileSync("stockroom_server/.dart_tool/demo.json"));
async function input(label, text) {
  await click(label);
  await call("Input.insertText", { text });
  await sleep(250);
}
async function login(role) {
  await wait("Welcome back");
  await input("Email", role + "@stockroom.example");
  await input("Password", pass[role]);
  await click("Sign in");
  await wait("Overview");
  await sleep(450);
  const cookies = (await call("Storage.getCookies")).cookies;
  assert(cookies.some((c) => c.name.endsWith("_refresh") && c.httpOnly));
  assert(authorization);
  console.log(role, "signed in, HttpOnly");
}
async function logout() {
  await click("Account menu");
  await click("Sign out");
  authorization = undefined;
  await wait("Welcome back");
}
async function go(route) {
  await run("location.hash='/" + route + "'");
  await sleep(1100);
}
async function size(width, height) {
  await call("Emulation.setDeviceMetricsOverride", {
    width,
    height,
    deviceScaleFactor: 1,
    mobile: false,
  });
  await sleep(650);
}
async function shots(name) {
  for (const [w, h] of [
    [360, 850],
    [768, 1024],
    [1280, 800],
    [1440, 900],
  ]) {
    await size(w, h);
    const { data } = await call("Page.captureScreenshot", { format: "png" });
    writeFileSync(
      out + "/" + name + "-" + w + ".png",
      Buffer.from(data, "base64"),
    );
  }
}
// Browser-side contract probes use the session established by Flutter.
async function probe(path, params = {}, error) {
  const r =
    await run(`fetch('http://localhost:8080/${path}',{method:'POST',credentials:'include',
 headers:{Authorization:${JSON.stringify(authorization)},'Content-Type':'application/json','x-serverpod-auth-mode':'cookie'},
 body:JSON.stringify(${JSON.stringify(params)})}).then(async r=>[r.status,await r.text()])`);
  if (error) {
    assert(
      r[0] >= 400 && r[1].includes(error),
      path + " expected " + error + " got " + r[0],
    );
    return;
  }
  assert.equal(r[0], 200, path);
  return JSON.parse(r[1]);
}
async function lose(path) {
  drop = true;
  await call("Fetch.enable", {
    patterns: [
      { urlPattern: "http://localhost:8080/" + path, requestStage: "Response" },
    ],
  });
}
async function resume() {
  assert.equal(drop, false);
  await call("Fetch.disable");
}
const timer = setTimeout(() => {
  chrome.kill();
  process.exit(2);
}, 180000);
try {
  const t = (await call("Target.getTargets")).targetInfos.find(
    (t) => t.type === "page",
  );
  sid = (
    await call("Target.attachToTarget", { targetId: t.targetId, flatten: true })
  ).sessionId;
  await call("Network.enable");
  await call("Browser.setDownloadBehavior", {
    behavior: "allow",
    downloadPath: out,
  });
  await size(1440, 900);
  await load();
  await login("manager");
  await load();
  await wait("Overview");
  const today = (await probe("dashboard/summary")).businessDate;
  const product = {
    sku: "QA-041",
    name: "Alder notebook",
    sellingPriceMinor: 5990,
    unitCostMinor: 2500,
    reorderThreshold: 5,
  };
  const lookup = () =>
    probe("product/list", {
      query: product.sku,
      archived: false,
      lowStockOnly: false,
      category: null,
      offset: 0,
      limit: 10,
    });
  let item = (await lookup()).items[0];
  if (restart) {
    assert.equal(item.onHand, 4);
    assert.equal((await probe("sale/get", { saleId: 1 })).totalMinor, 5990);
    assert.equal(
      (await probe("dashboard/summary")).finances.todayRevenueMinor,
      "5990",
    );
    await logout();
    console.log("PASS: restored business state via browser after restart");
  } else {
    assert.equal(item, undefined);
    const draft = await probe("product/create", {
      input: { ...product, sku: "QA-OLD" },
    });
    assert.equal(
      (
        await probe("product/update", {
          id: draft.id,
          input: { ...product, sku: "QA-OLD", name: "Retired" },
        })
      ).name,
      "Retired",
    );
    assert.equal(
      (await probe("product/archive", { id: draft.id })).isActive,
      false,
    );
    item = await probe("product/create", { input: product });
    const id = item.id;
    console.log("Product ready", id, item.onHand);
    assert.equal(item.onHand, 0);
    await go("inventory");
    await click("Receive stock");
    await click("Select product");
    await wait(product.name);
    await click(product.name);
    await input("Quantity", "6");
    await lose("stock/receive");
    await click("Receive stock");
    await wait("Retry original request");
    await resume();
    await click("Retry original request");
    await wait("Movement confirmed");
    await click("Done");
    assert.equal((await lookup()).items[0].onHand, 6);
    const command = {
      productId: id,
      requestId: crypto.randomUUID(),
      delta: -1,
      reason: "Damaged in transit",
    };
    assert.equal((await probe("stock/adjust", { command })).quantityAfter, 5);
    await go("products");
    await shots("products");
    await go("inventory");
    await wait("Damaged in transit");
    await shots("inventory");
    await logout();
    await login("staff");
    assert(!("finances" in (await probe("dashboard/summary"))));
    assert(!("unitCostMinor" in (await lookup()).items[0]));
    await shots("staff");
    await go("sales");
    assert.equal((await lookup()).items[0].onHand, 5);
    await click("Add product");
    await wait(product.name);
    await click(product.name);
    await click("Review sale");
    await lose("sale/create");
    await click("Confirm sale");
    await sleep(1000);
    await resume();
    await click("Review pending sale");
    await click("Retry unchanged");
    await sleep(700);
    assert.equal((await lookup()).items[0].onHand, 4);
    await probe(
      "sale/create",
      {
        command: {
          requestId: crypto.randomUUID(),
          lines: [{ productId: id, quantity: 5, expectedUnitPriceMinor: 5990 }],
        },
      },
      "insufficientStock",
    );
    await shots("sales");
    await logout();
    await login("manager");
    await probe("product/update", {
      id,
      input: { ...product, sellingPriceMinor: 9990 },
    });
    const receipt = await probe("sale/get", { saleId: 1 });
    assert.equal(receipt.totalMinor, 5990);
    assert.equal(receipt.lines[0].unitPriceMinor, 5990);
    const dashboard = await probe("dashboard/summary");
    assert.equal(dashboard.todaySaleCount, 1);
    assert.equal(dashboard.finances.todayRevenueMinor, "5990");
    assert.equal(dashboard.finances.inventoryValueMinor, "10000");
    await shots("manager");
    await go("reports");
    await wait("Export CSV");
    await click("Today");
    await sleep(500);
    await shots("reports");
    await click("Export CSV");
    await sleep(1200);
    const file = out + "/stockroom-sales-" + today + "_" + today + ".csv";
    const records = readFileSync(file, "utf8").split("\r\n");
    assert.equal(records.length, 3);
    const [header, row, empty] = records;
    assert.equal(
      header,
      "receipt_id,sold_at_utc,sold_at_ist,line_count,total,currency",
    );
    assert.equal(empty, "");
    const [rid, utc, ist, n, value, currency] = row
      .replaceAll('"', "")
      .split(",");
    const [key, time, count, amount, cc] = sql(
      'select id,"soldAt","lineCount","totalMinor","currencyCode" from sale',
    ).split("|");
    assert.deepEqual(
      [rid, n, value, currency],
      [
        key,
        count,
        Math.floor(amount / 100) + "." + String(amount % 100).padStart(2, "0"),
        cc,
      ],
    );
    assert.equal(Date.parse(utc), Date.parse(time + "Z"));
    assert.equal(Date.parse(ist), Date.parse(utc));
    assert(ist.endsWith("+05:30") && ist.startsWith(today));
    assert.equal(sql("select count(*) from stock_movement"), "3");
    await logout();
    await load();
    await wait("Welcome back");
    console.log(
      "PASS: roles, recovery, receipts, inventory, dashboard, reporting, CSV and logout",
    );
  }
} finally {
  chrome.kill();
  server.close();
  clearTimeout(timer);
}
