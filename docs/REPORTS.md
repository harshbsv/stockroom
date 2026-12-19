# Sales reporting · M3.3

The manager can open Reports, choose Today, Last 7 days (default) or Custom
dates, open receipts and download the selected period. [API contract](API_SPEC.md#m33-sales-reporting)
and [captures](screenshots/m3.3/) accompany this guide.

## Five files to study first

1. [ReportEndpoint](../stockroom_server/lib/src/reports/report_endpoint.dart) defines the two generated RPCs and requires login.
2. [ReportService](../stockroom_server/lib/src/reports/report_service.dart) handles authorization, dates, database snapshots and exact arithmetic.
3. [Sales CSV](../stockroom_server/lib/src/reports/sales_csv.dart) defines every public column and its encoding.
4. [SalesReportViewModel](../stockroom_flutter/lib/features/reports/sales_report_view_model.dart) coordinates filters, async work and file delivery.
5. [SalesReportView](../stockroom_flutter/lib/features/reports/sales_report_view.dart) owns the model and connects the date filter, summary, transaction list and receipt dialog.

## From a calendar selection to a receipt

A date is a calendar label. Flutter uses the device clock shifted to IST for
presets and passes calendar components from the picker. The server checks the
workspace zone, parses both dates strictly and subtracts 05:30 from each
local midnight. For December 19, 2026 the range starts at December 18
18:30 UTC and ends just before December 19 18:30 UTC. Adding a day to the
last midnight includes fractional seconds and avoids counting the boundary
twice. Fixed offset arithmetic is limited to modern Kolkata dates.

The service resolves active membership inside a repeatable-read transaction.
Both queries bind the same workspace and UTC bounds. The page query orders
by soldAt and then id, descending, so even simultaneous receipts have a
defined order. No function wraps the timestamp column. PostgreSQL can
scan sale_history (workspaceId, soldAt, id) backwards. LIMIT and OFFSET
return just the requested rows. Flutter uses ten per page.

The aggregate query omits LIMIT and OFFSET. COUNT and SUM process every
matching sale inside PostgreSQL and return one row even beyond the last
page. Both reads see the same committed snapshot. A later page, refresh or
export starts a new snapshot. If a sale arrives between requests, totals
can change and offset pagination can repeat a row. Refresh from page one.

Every committed sale is complete in this schema. The immutable sale total
captures what the customer paid. A changed catalog price cannot rewrite
yesterday's revenue. Lines count distinct sale lines, not units. No join
to the catalog or its costs is needed.

PostgreSQL sums bigint into numeric. Casting the sum to text before the
driver reads it preserves every digit. For nonnegative revenue R and count
N, integer division of (R + floor(N/2)) by N rounds half up. For example,
303 paise over two sales gives 152 paise. Empty periods use zero.
Dart BigInt handles the calculation and Flutter formatting. Counts, IDs
and individual amounts must fit 2^53 − 1 before crossing the JSON boundary.

## Download path

The export reuses the authorized predicate and reads at most maxRows + 1.
The extra record detects overflow before any file is created. A manager
can narrow the range. Even a single day above 5,000 sales cannot be
exported in this version.

CSV records end in CRLF. Text fields get double quotes, with each embedded
quote doubled. This preserves commas and line breaks. A spreadsheet can
still evaluate a quoted formula. The encoder first prefixes an apostrophe
for formula markers, including leading whitespace, tabs, line breaks and
full-width variants. Numeric fields come from validated integers. Division
and a two-digit remainder produce decimal rupees. The export has no free-form
customer data, costs, membership IDs or authentication fields.

[ReportsRepository](../stockroom_flutter/lib/features/reports/reports_repository.dart)
wraps the generated client and translates failures. The route owns a
ChangeNotifier. A revision counter rejects stale reads, and disposal
invalidates pending downloads and clears data. Session changes replace the
shell. While exporting, duplicates and filter changes are disabled. Export
errors leave the report available for retry unless access was denied.

[Browser download](../stockroom_flutter/lib/features/reports/browser_download.dart)
uses the existing package:web dependency. The browser encodes the CSV string
in a UTF-8 Blob. A temporary anchor downloads the object URL using a filename
built from validated dates. The URL is revoked after 30 seconds. A click
requests a download. Browser settings control final storage. Native platforms
display a web-only message. No filesystem plugin was added.

## Verification and baseline

M3.2 is committed at f7682b9. Dashboard tests passed before implementation.
Its [existing limits](DASHBOARD.md#verification-and-limits) remain. The
dashboard refreshes on demand, recalculates active inventory valuation and
has only been checked on small data. Small chart values may render below a
pixel. Reporting adds no tables or indexes. Keep all three supplemental
scripts in [setup order](SETUP.md#m21-stock-ledger) and retain the documented
schema verifier differences for the partial membership index and composite
foreign keys. Do not auto-repair them away.

Run dart test from stockroom_server and flutter test --no-pub from
stockroom_flutter. The [report tests](../stockroom_server/test/integration/report_endpoint_test.dart)
use an ephemeral database, the three SQL scripts and a shared balanced
[ledger fixture](../stockroom_server/test/integration/historical_sale.dart).
The limit test lowers maxRows to one for two matching sales and checks
the exact limit separately. [Flutter tests](../stockroom_flutter/test/reports_test.dart)
exercise late responses, access loss, downloads and responsive states.

For a browser check use a separate disposable local database, the normal
development provisioning procedure and synthetic sales only. The December
19 check used a temporary harness with 28 balanced fixture sales, including
one outside December 13–19. Sign in as manager in Chrome, select the range,
leave the first ten rows visible and click Export CSV. Parse the downloaded
file as UTF-8 CSV. Compare each row in order with the following read-only
query on the isolated fixture database.

```sql
SELECT id, "soldAt", "lineCount", "totalMinor", "currencyCode"
FROM sale
WHERE "workspaceId" = (SELECT id FROM workspace WHERE name = 'Cedar & Finch Supply')
  AND "soldAt" >= TIMESTAMP '2026-12-12 18:30'
  AND "soldAt" < TIMESTAMP '2026-12-19 18:30'
ORDER BY "soldAt" DESC, id DESC;
```

Both timestamps must denote the stored UTC instant, with Z and +05:30
respectively. Compare the decimal amount with the integer quotient and
remainder of totalMinor divided by 100. All six fields matched in all
27 rows of stockroom-sales-2026-12-13_2026-12-19.csv. Revenue was ₹4,350.80
and average sale ₹161.14. The temporary browser harness and credentials
are excluded from the repository.

## Rust and PostgreSQL equivalent

An Axum handler could extract the authenticated principal, then resolve
active manager membership in a SQLx repeatable-read transaction. Parse
NaiveDate inputs, use chrono-tz Asia/Kolkata for midnight conversion and
bind UTC timestamps to the existing timestamp columns. Reuse the same
predicate and ordering for the aggregate, page and capped export queries.
Map SUM to a decimal string and use num_bigint for division. Return only
the public summary DTO. For downloads, neutralize dangerous text before
passing fields to csv::Writer, set a CRLF terminator and return UTF-8 bytes
with a CSV content type and a date-derived attachment filename. Check the
extra row before starting the HTTP response so overflow remains a typed
error. Preserve the authorization, precision and midnight tests.
