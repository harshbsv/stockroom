# Typed endpoint contract

These are proposed logical names and DTO shapes, not generated Dart signatures. Implement and generate actual methods using the installed Serverpod version. Prefer typed endpoint calls, not ad-hoc REST for Flutter. Request DTOs omit authoritative data (workspaceId/role/actor/price totals). Resolve logged-in membership from Session in every business endpoint.

## Read calls

| Endpoint method | Input | Output | Permission |
| --- | --- | --- | --- |
| session.me | none | SessionContext (memberId, workspace display, role, currency, timeZone) | any active member |
| dashboard.summary | none (server today) | DashboardSummary with manager-only finances | active members |
| product.list | query, archived, lowStockOnly, category, offset, limit | ProductPage<Row>, total/hasMore | members |
| product.get | productId | ProductDetails | members |
| stock.history | productId?, date interval?, offset, limit | MovementPage | manager |
| sale.list | date interval?, offset, limit | SalePage | members |
| sale.get | saleId | SaleDetails including snapshots and quantity | members |
| report.sales | localStartDate, localEndDate, offset, limit | SalesReportPage plus summary | manager |
| report.exportSales | same local dates, max export rows | CSV-ready authorized bounded sales records (or typed CSV response) | manager |

DTO projections ensure staff never receive unit cost, inventory value or private movement/actor details. Return safe display data only. Paginate using bounded offset and stable sort tiebreaker (name/id or date/id); validate offset and date span.

## Write calls

### product.create(input)
Manager only. Input: sku, name, description?, category?, sellingPriceMinor, unitCostMinor, reorderThreshold. Create at onHand=0, active. Return safe product details. Normalize/check SKU. Duplicate SKU → conflict.

### product.update(id, input)
Manager only. Input same editable fields, no onHand. Apply inside a transaction using a scoped lock or atomic conditional update so concurrent stock changes are not overwritten. Do not hard-delete product or allow price edit to change past sales.

### product.archive(id)
Manager only. Scoped lock, require onHand=0, then set active=false. Repeated archive may return same state. Archive rule is enforced with stock writes, not just a UI button.

### stock.receive(command) / stock.adjust(command)
Manager only. ReceiptCommand accepts productId, requestId, positive quantity and optional reason. AdjustmentCommand accepts productId, requestId, nonzero signed delta and required reason. Trimmed reasons are limited to 500 characters. The maximum magnitude is 100,000 units and balances must stay within 0–1,000,000.

Use one standard UUID per manual command, retaining it for retries. The workspace-scoped key covers both methods. The canonical payload includes actor membership, movement type, product, signed delta and normalized reason. A matching retry returns the original MovementResult even after later changes. Changed intent returns idempotencyConflict. New commands lock the product and update its balance in the same transaction as the append.

### stock.history(query)
Managers only. MovementQuery accepts optional productId and UTC instants from (inclusive) and until (exclusive). When both are given, the interval must be positive and at most 90 days. Offset starts at 0 and limit defaults to 25 (1–100). MovementPage contains items and hasMore, newest first by createdAt then id. MovementResult contains id, productId, actorMembershipId, type, quantityBefore, quantityDelta, quantityAfter, reason and createdAt. Internal fingerprints and authentication identifiers stay on the server.

### sale.create(command)
Manager or staff. Input:
- requestId (UUID)
- list of CartLineInput(productId, quantity, expectedUnitPriceMinor)
- optional UI note only if added intentionally; defer otherwise.

Canonicalize the request: validate bounds, reject duplicate line with contradictory expected prices; merge quantities for duplicate product ID and sort IDs. Check repeated ID content. Transaction:
1. Resolve scoped active membership and authoritative role.
2. Establish idempotency with workspace/requestId unique index. Lock requested product rows in deterministic order; verify all IDs belong to workspace and are active.
3. Re-read quantities and prices under lock. If price differs from expected, return stalePrice and abort; if insufficient stock, return insufficientStock and abort. No partial writes.
4. Compute exact totals in integer paise. Insert sale (requestId + canonical fingerprint), all sale lines and stock movements; update only quantity/state fields intentionally. Every write uses the same transaction.
5. Commit and return SaleDetails. On concurrent duplicate unique-constraint conflict roll back all effects; fetch existing committed sale and compare request content before returning. Reusing ID with different payload is a conflict. Never retry an ambiguous network failure with a new ID until outcome is reconciled.

### Error envelope

Use Serverpod serializable exception or typed result appropriate to its stable version. Define consistent codes:
- unauthenticated, forbidden, notFound
- validationFailed (safe field errors)
- duplicateSku, conflict, idempotencyConflict
- insufficientStock, stalePrice, inactiveProduct
- unexpected (opaque, correlation ID optionally in logs)

Do not leak raw SQL, internal stack traces, secrets or existence of inaccessible workspace records. UI handles transient network errors separately and offers retry. Auth callbacks invalidate session on sign out; business endpoint error never triggers arbitrary automatic writes.

## Acceptance checks

- Same ID or malicious request cannot access another workspace.
- Staff calling manager-only methods directly gets denied.
- Two concurrent requests against the last item cannot both commit; matching retries create one sale.
- Invalid prices, oversized cart/page and archive of nonzero stock rejected.
- Generated client compiles and exposes every implemented method; no handwritten generated code.

## M2.3 generated sales contract

All three methods require an authenticated active manager or staff member.

- `sale.create(SaleCommand)` returns SaleDetails. The request fingerprint
  includes the verified membership and the sorted, merged product IDs,
  quantities and expected prices. A different actor reusing the same
  workspace UUID receives idempotencyConflict.
- `sale.get(int saleId)` returns SaleDetails or notFound for an unavailable
  sale, including other workspaces.
- `sale.list(SaleQuery)` returns SalePage with items and hasMore. Optional
  UTC from is inclusive and until is exclusive. A paired interval must be
  positive and at most 90 days. Offset starts at zero. Limit defaults to 25
  and accepts 1–100. Sort is soldAt descending, then id descending.

SaleSummary exposes id, soldAt, currencyCode, totalMinor and distinct lineCount.
SaleDetails also includes lines in ascending product ID order. Each line
contains productId, skuSnapshot, productNameSnapshot, quantity, unitPriceMinor
and lineTotalMinor. The server keeps request keys, fingerprints, actor IDs
and costs private. SaleError identifies business errors. Session and
membership failures use the existing authentication and AccessDenied paths.

## M3.1 dashboard.summary

Call `client.dashboard.summary()` after authentication. The server resolves
one active membership. The caller cannot choose a workspace, role or clock.

| DashboardSummary field | Meaning |
| --- | --- |
| businessDate | Server's current Asia/Kolkata date, YYYY-MM-DD |
| todaySaleCount | Number of committed sales for that day |
| lowStockCount | All active products with onHand at or below reorderThreshold |
| lowStockProducts | First five matching products by name then ID, ascending. Only id, name, sku, onHand and reorderThreshold |
| recentSales | Latest five committed SaleSummary records across all dates by soldAt then ID, descending |
| finances | DashboardFinances for managers only. Omitted on the staff wire response |

Both roles already have sale.list permission, including each individual
receipt total. Staff get no aggregate money, cost, valuation or trend.
Managers receive todayRevenueMinor, inventoryValueMinor and revenueTrend.
The trend has seven DailyRevenue entries ordered oldest to newest through
businessDate. Each has businessDate and revenueMinor. Missing days use "0".
All three aggregate monetary fields are **unsigned decimal strings of integer
INR paise**, including small values. Parse with BigInt.parse, never double.
Existing SaleSummary.totalMinor remains an integer under the single-sale limit.

Business days use inclusive local midnight and exclusive next midnight.
Inventory metrics describe current active products. Authentication and
AccessDenied errors follow the existing session contracts. DashboardError
with code overflow prevents returning unsafe numeric identifiers or counts.

## M3.3 sales reporting

Both RPCs require login and exactly one active manager membership. The server
resolves the workspace. Both take required positional localStartDate and
localEndDate strings in YYYY-MM-DD form, inclusive, from 1970 onwards in
Asia/Kolkata. The interval must contain 1–90 calendar days. Named arguments
below are explicit in the generated 4.2 client.

- `report.sales(start, end, offset: 0, limit: 25)` returns SalesReportPage.
  Offset is a nonnegative web-safe integer and limit is 1–100. Items are
  SaleSummary records ordered by soldAt then id descending. saleCount is
  the exact whole-period count. revenueMinor and averageMinor are decimal
  strings of integer INR paise for that period. Round average to nearest
  paise, ties up. Empty reports have zero for all three metrics.
- `report.exportSales(start, end, maxRows: 5000)` returns CSV text, newest
  first. maxRows may lower the ceiling to 1–5000. One row per sale, with
  receipt_id, sold_at_utc, sold_at_ist, line_count, total and currency.
  Total is decimal rupees with two digits after the point. Empty exports
  contain only the header. Flutter Web saves the string as UTF-8.

Authentication and AccessDenied follow session conventions. ReportError codes
are validationFailed, overflow and exportTooLarge. No partial CSV is returned.
Each call gets a fresh database snapshot. See [Reports](REPORTS.md).
