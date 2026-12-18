# M2.3 sales engine study guide

## Five files to read in order

1. [sale_endpoint.dart](../stockroom_server/lib/src/sales/sale_endpoint.dart) gives the entire login-protected public surface.
2. [cart.dart](../stockroom_server/lib/src/sales/cart.dart) turns client input into a validated command with a stable identity.
3. [sale_service.dart](../stockroom_server/lib/src/sales/sale_service.dart) connects authorization, ordered row locking, replay, pricing and persistence. Follow create through _record and _details.
4. [003_sale_constraints.sql](../stockroom_server/sql/003_sale_constraints.sql) shows what PostgreSQL enforces independently at write time and commit.
5. [sale_endpoint_test.dart](../stockroom_server/test/integration/sale_endpoint_test.dart) demonstrates failures and races using real sessions, then verifies the ledger against stored balances.

## Relationships and historical truth

A [Sale](../stockroom_server/lib/src/stock/sale.spy.yaml) belongs to a workspace
and records the membership that created it. A [SaleLine](../stockroom_server/lib/src/sales/sale_line.spy.yaml)
belongs to that workspace, sale and product. One row represents each distinct
product. One negative StockMovement points to that sale and product pair.
Composite foreign keys prevent mixing workspaces. Manual movements retain a
null sale ID and follow the existing stock rules.

The product ID provides a link to the catalog. A receipt must still say what
was sold if a manager later changes the name, SKU or selling price, or archives
the product. Each line therefore captures those three values under lock.
Detail reads and retries use only the saved header and lines. Neither staff
nor managers receive confidential costs through the sales DTOs.

## One transaction from cart to ledger

1. Resolve membership from the authenticated session with a shared lock.
   This keeps the verified workspace and role stable during the write.
2. Validate the UUID and merge duplicate products with equal quotes. Reject
   contradictory prices, empty carts, more than 50 distinct products or more
   than 100,000 combined units of a product.
3. Check the workspace request key before consulting the catalog. Lock all
   matching workspace products using ORDER BY id FOR UPDATE. Check the key
   again after any lock wait, before rejecting an exhausted or archived item.
4. Check every requested ID, active status, current price and available stock.
   Calculate each subtotal from the locked selling price. Capture one UTC
   timestamp for the receipt and movements.
5. Insert the header and snapshots, update only product onHand and updatedAt,
   then append the movements. All calls share the same transaction object.
   PostgreSQL checks the final line count, sum, actor and matching deductions
   at commit. A later line insert also triggers verification, preventing a
   committed receipt from being extended.

If the final movement insert fails, PostgreSQL discards the earlier inserts
and balance updates as well. The rollback test forces precisely that failure
on the second product and queries all four tables afterwards. Sequence IDs
can have gaps after rollback. They are identifiers, not a count of receipts.

## Lock order and retry identity

For carts [8, 3] and [3, 8], both transactions ask for product 3 first.
The waiter cannot hold 8 while waiting for 3, which removes this circular
wait. Existing receipts, adjustments, edits and archive actions lock the
same product rows. Other database resources can still cause contention.

A versioned JSON fingerprint contains the verified actor and sorted triples
of product ID, merged quantity and quoted paise. It is a canonical comparison
record, not a secret. Equivalent reordered carts match. A changed actor,
price or quantity conflicts. The unique workspace/request index arbitrates
even disjoint carts racing on one key. On its specific SQLSTATE 23505 error,
the service waits for rollback, opens a fresh transaction, reauthorizes and
compares the winner. Other database failures propagate. A caller uncertain
about a response must preserve the same UUID and cart for reconciliation.

The [race helper](../stockroom_server/test/integration/transaction_race.dart)
holds a product or advisory lock until PostgreSQL reports both contenders
blocked. Per-test rollback is disabled so the independent sessions can see
committed fixtures and one another's writes.

## Exact money

Three units at 199 paise cost exactly 597 paise. PostgreSQL bigint and Dart
integers avoid binary fractional rounding. Unit prices are bounded at
100,000,000 paise. Before multiplying, the service checks that the unit
price fits within the remaining sale budget divided by quantity using
integer division. This bounds the product and the subsequent sum at
1,000,000,000,000 paise, below the exact integer limit on Flutter Web.

## Transfer to Rust

Represent validated quantities and paise as newtypes over i64. Use a
BTreeMap keyed by product ID to normalize the cart. Keep an explicit SQL
ORDER BY for lock acquisition even when the in-memory map is ordered.
With SQLx, start one PostgreSQL transaction and pass its mutable connection
through every query. Use checked_mul and checked_add alongside business
limits. Return typed domain errors for stale prices and insufficient stock.
Inspect the SQLSTATE and constraint name on a duplicate, roll back before
re-reading on a fresh transaction, and preserve the fingerprint format if
both implementations share a database. Exercise contention using independent
pool connections and a database lock barrier.

## M2.4 Flutter study guide

### Five files to read first

1. [cart_view_model.dart](../stockroom_flutter/lib/features/sales/cart_view_model.dart) owns one session's draft, derived estimates, validation, confirmation and recovery.
2. [sales_repository.dart](../stockroom_flutter/lib/features/sales/sales_repository.dart) wraps the generated sale client and distinguishes domain errors, denials and uncertain outcomes.
3. [sales_view.dart](../stockroom_flutter/lib/features/sales/sales_view.dart) connects product selection, quantity edits, confirmation and the responsive history panel.
4. [sales_history_view_model.dart](../stockroom_flutter/lib/features/sales/sales_history_view_model.dart) translates India dates to UTC, pages the results and rejects late responses.
5. [receipt.dart](../stockroom_flutter/lib/features/sales/receipt.dart) renders the same immutable details after checkout and when reopening a sale through SaleDetailsViewModel.

### Cart and money

The router owns a CartViewModel for the verified membership. Leaving Sales
and returning preserves the draft. Sign-out or a changed membership removes
the protected cart. Each product ID maps to one immutable row with the label,
selling price, selected quantity and reported availability. Selecting the same
product increments its quantity. The estimated total is derived each time
from the sum of integer price times quantity. For example, two items at
2,995 paise total 5,990 paise. Integer division and a padded remainder render
₹59.90. No conversion to double is involved.

The client checks 1–100,000 units, availability, 50 distinct products and
the sale total ceiling. It displays an estimate. PostgreSQL row locks and
the backend price checks determine what can commit.

### Confirmation and network failure

Review shows the actual lines and estimate. Cancel leaves the draft alone.
Explicit confirmation freezes one UUID and the generated SaleCommand in
JSON alongside product labels. The repository saves it before sending and
refuses to overwrite a different outstanding command. The cart locks while
sending. A typed business rejection keeps quantities, refreshes quotes and
availability and requires another review. An unavailable line can be removed.

A lost response may follow a commit. The locked cart offers explicit replay
with the frozen UUID and command. This can execute a previously undelivered
sale. A later access denial cannot establish the original result. Only a
confirmed success clears the purchased rows. After a confirmed rejection
the next reviewed attempt gets a fresh ID.

Web uses sessionStorage scoped by origin, tab, API host and membership,
separate from inventory operations. Only submitted, unresolved sales are
recoverable on reload. Drafts are in memory. The saved payload contains
product labels, IDs, quantities and quotes, with no costs or credentials.
Same-origin scripts can read it. Closing a tab, clearing data, switching
devices or restarting a native app can lose the pending record. Tabs do not
coordinate. Check history and reconcile manually before re-entering a lost
request. A storage failure prevents a new submission.

### Receipts and synchronization

A successful or replayed sale supplies immutable receipt details. Reopening
a receipt calls sale.get. Both paths display stored name, SKU, units, quoted
sale-time price, line totals, time and server total without catalog lookups.
The post-sale product reads are separate availability checks. A failed
availability check never turns a confirmed sale into a retry.

ChangeNotifier listeners react to the new receipt ID. Sales history reloads
its first page with active filters. Products and manager Inventory reload
when opened, or remount if a pending sale finishes while they are visible.
Staff have no movement-history access. Other tabs require a manual refresh.
No sockets or background resubmission are involved.

The Rust patterns above apply unchanged to this client contract. In
particular, keep the UUID and canonical fingerprint format stable during
a backend migration so outstanding retries can still be reconciled.
