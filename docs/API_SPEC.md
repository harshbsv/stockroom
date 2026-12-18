# Typed endpoint contract

These are proposed logical names and DTO shapes, not generated Dart signatures. Implement and generate actual methods using the installed Serverpod version. Prefer typed endpoint calls, not ad-hoc REST for Flutter. Request DTOs omit authoritative data (workspaceId/role/actor/price totals). Resolve logged-in membership from Session in every business endpoint.

## Read calls

| Endpoint method | Input | Output | Permission |
| --- | --- | --- | --- |
| session.me | none | SessionContext (memberId, workspace display, role, currency, timeZone) | any active member |
| dashboard.summary | optional as-of local date (prefer server today) | DashboardSummary (sales, low-stock, recent sales, optional manager-only inventory value) | members |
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
Manager only. Input: requestId, productId, quantity (receive positive), signed delta (adjust), reason. Resolve actor. Lock scoped active product, validate, update quantity, append movement and commit. Match repeated ID to canonical payload, return original movement result; same ID different intent conflict. Return new stock and movement ID. Receipt is a separate operation rather than implicit new stock.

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
