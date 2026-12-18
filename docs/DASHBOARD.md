# M3.1 dashboard backend study guide

## Read these five files first

1. [dashboard_endpoint.dart](../stockroom_server/lib/src/dashboard/dashboard_endpoint.dart) shows the authenticated, argument-free entry point.
2. [authorization.dart](../stockroom_server/lib/src/session/authorization.dart) resolves the session identity and active membership. Notice the shared membership lock inside a transaction.
3. [dashboard_service.dart](../stockroom_server/lib/src/dashboard/dashboard_service.dart) contains the snapshot, interval calculation, parameterized SQL and DTO mapping.
4. [dashboard_summary.spy.yaml](../stockroom_server/lib/src/dashboard/dashboard_summary.spy.yaml) separates operational fields from the optional manager finance object.
5. [dashboard_endpoint_test.dart](../stockroom_server/test/integration/dashboard_endpoint_test.dart) exercises committed transactions, exact boundaries, staff serialization and large valuations.

## One consistent snapshot

A repeatable-read PostgreSQL transaction covers authorization and four data
queries. This avoids seeing a sale in today's revenue while reading the
inventory from before its deduction. Every query uses the same transaction
and authorized workspace ID. The SQL fragments that select financial columns
are fixed server literals selected by the verified role. Values are bound
through Serverpod QueryParameters. No queries run per product or sale.

| Read | Work in PostgreSQL | Rows returned |
| --- | --- | --- |
| Sales | Filter UTC range, group by elapsed day, count sales and sum committed totalMinor for managers | Up to seven for managers, one for staff |
| Inventory | Filter active products, count onHand <= reorderThreshold, sum cost times stock for managers | One |
| Low stock | Apply the same predicate, project public fields, order by name and ID | At most five |
| Recent sales | Scoped ORM query ordered by soldAt and ID descending | At most five |

The service fills missing dates in Dart. The complete counts do not depend
on the preview limits. Recent sales can predate the trend window.

## Dates and amounts

The workspace constraint currently permits only Asia/Kolkata. For the modern
demo calendar, shift the server UTC clock forward 330 minutes to determine
the business date. Subtract that offset from its midnight to find the UTC
lower bound. For example, 18 December 2026 spans 17 December 18:30 UTC
inclusive through 18 December 18:30 UTC exclusive. The seven-day interval
begins six local midnights earlier. PostgreSQL groups by the whole days in
the timestamp difference from that lower bound. The range predicate compares
the original indexed column. Revisit this calculation with timezone-aware
calendar boundaries before adding other zones or historical offset rules.

Revenue sums immutable sale headers. Changing today's product price cannot
rewrite yesterday's revenue. Inventory valuation uses the current unit cost
and balance of each active product, including any current cost edits. It is
a point-in-time value, not an inventory valuation history.

PostgreSQL SUM(bigint) yields numeric. The valuation query also casts cost
to numeric **before** multiplying. COALESCE supplies zero for empty stock.
Aggregate money travels as base-10 text to avoid any conversion to a
floating-point number or a JavaScript integer outside the safe range.
Counts and IDs pass an explicit safe-integer check. Only managers run
financial aggregates. Staff retain individual authorized SaleSummary values.
The generated serializer omits the null finances field entirely.

## Index review

The existing sale_history index begins with workspaceId, then soldAt and id.
It supports the date range and recent-sale ordering. The product_workspace_catalog
index begins with workspaceId and isActive, then name and id. It can support
the low-stock list order. Comparing two changing columns still requires
evaluating the low-stock predicate. Valuation must inspect active balances.

Read-only EXPLAIN on the small development database used sale_history for
the sales range and a bitmap scan plus sort for recent sales. PostgreSQL
preferred sequential scans for the small product table. These are local
plan observations, not load benchmarks. No new index was justified. If a
larger workload shows expensive low-stock previews, measure a partial index
on workspaceId, name and id restricted to active low-stock products before
proposing a migration. Include its write cost on every balance change.

## Rust and PostgreSQL

With SQLx, begin one transaction and set REPEATABLE READ before the first
query. Resolve the session membership inside it. Bind workspace and UTC
range using typed parameters. Use chrono or time for date arithmetic and
chrono-tz if supporting multiple zones. Keep the SQL numeric aggregates
and decode their text projections as String, or parse into a BigInt for
further arithmetic. Use checked conversions for JSON numeric fields.
A Serde response can hold Option<DashboardFinances> with
`#[serde(skip_serializing_if = "Option::is_none")]`. Build it only for a
verified manager. Test the serialized staff JSON and the exact midnight
edges against a real PostgreSQL test database.

## M3.2 Flutter dashboard study guide

### Five files to read first

1. [dashboard_repository.dart](../stockroom_flutter/lib/features/dashboard/dashboard_repository.dart) wraps the generated EndpointDashboard, preserving server errors and translating connection and authorization failures.
2. [dashboard_view_model.dart](../stockroom_flutter/lib/features/dashboard/dashboard_view_model.dart) owns the current request revision, presentation snapshot, loading and error state. Follow refresh and formatPaise.
3. [dashboard_view.dart](../stockroom_flutter/lib/features/dashboard/dashboard_view.dart) shows route ownership, ListenableBuilder, refresh, receipt navigation and responsive panel placement.
4. [dashboard_widgets.dart](../stockroom_flutter/lib/features/dashboard/dashboard_widgets.dart) contains the adaptive metric grid and actionable preview rows.
5. [revenue_chart.dart](../stockroom_flutter/lib/features/dashboard/revenue_chart.dart) converts exact daily amounts into native Flutter bars and accessible labels.

### Data and authorization

The application constructs DashboardRepository from client.dashboard and
injects it through the router and WorkspaceShell. Overview owns and disposes
a DashboardViewModel. It loads the summary when mounted. Nothing in build
queries the backend.

PostgreSQL already sees the complete workspace, the active membership and
the committed sales and inventory in one consistent snapshot. Flutter only
has two short previews. Never sum those previews to infer counts, revenue
or valuation. The manager receives current valuation plus today's revenue
and the seven-day series. Staff retain individual authorized receipt totals.
The ViewModel requires both the verified manager role and a supplied
finances object to build the financial presentation state. The backend
remains the security boundary.

### Refresh and navigation

Loading and successful or failed completion notify the listening widgets.
A refresh keeps the prior snapshot visible while in progress and shows a
progress bar. Each request gets a revision. Only the newest response may
replace data or show an error. Failure clears the old values and offers
Retry. The updated time is the client-observed success time in IST. The
business date comes separately from the server.

Returning from Products, Sales or Inventory mounts a new Overview and
fetches current data. A receipt ID change also replaces an already visible
dashboard if an outstanding checkout finishes after navigation. Session
changes discard the protected navigator and its ViewModel. Disposal clears
the snapshot and invalidates outstanding work. Changes from other tabs
require manual refresh. There are no subscriptions or polling.

A receipt row opens the existing sale.get dialog. An alert opens the shared
Products view with the SKU as its initial search. This uses the catalog's
existing name or SKU substring search, so more than one match is possible.

### Chart and layout

Parse each integer paise string with BigInt. Indian grouping and the last
two digits produce exact rupee labels. Each bar is proportional to the
largest supplied day. Integer division scales the ratio to millionths,
and only that dimensionless ratio becomes a Flutter width fraction. Very
small nonzero bars can fall below a pixel. Every value still has an exact
visible currency label and a semantic description including the full date.
Zero days have no fill. All-zero and empty series have separate messages.
Date labels use the supplied calendar dates without device timezone conversion.

The shell provides the available width after navigation and padding.
LayoutBuilder uses four, two or one metric columns according to width,
text scale and number length. At 790 logical pixels of content width the
activity panels can sit side by side. Narrow charts place tracks below
the labels. Icons supplement text and stock statuses use words as well
as color. The refresh control and interactive rows use Material focus
and keyboard behavior.

### Verification and limits

[Chrome captures](screenshots/m3.2/) use the existing fictional M2 inventory
and staff sale. No catalog or ledger writes are needed to view them.
The current server supports modern Asia/Kolkata only. It computes active
stock valuation on each request, and query plans were reviewed on a small
development dataset. No production-scale benchmark or live refresh is
implied. The M3.1 SQL extensions and expected verifier differences remain
as documented in [setup](SETUP.md).
