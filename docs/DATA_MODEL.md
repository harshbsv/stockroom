# Logical data model and invariants

This is a schema specification, not executable migration SQL or valid Serverpod model YAML. Implement models using the selected CLI version and validate generated migrations. IDs may use Serverpod's generated integer primary keys; authenticated identity must use the type required by the installed auth module. Money is integer INR paise; quantities are integer units.

## Relationship overview

    Workspace 1 ── * Membership * ── 1 AuthUser (Serverpod-managed)
    Workspace 1 ── * Product
    Workspace 1 ── * Sale 1 ── * SaleLine * ── 1 Product
    Workspace 1 ── * StockMovement * ── 1 Product
    Sale      0..1 ── * StockMovement

Each business object belongs to a workspace even where association through a parent would otherwise suffice. Do not let rows in one workspace refer to objects in another; enforce server scoping and, when supported, composite FK or equivalent database constraints.

## Entities

### Workspace
- id, name (nonempty max 100), currencyCode ('INR' in v0.1), timeZone ('Asia/Kolkata'), createdAt UTC.
- seeded workspace, no public workspace creation endpoint.

### Membership
- id, workspaceId FK, authUserId (type matching auth module), role enum manager/staff, active bool, createdAt UTC.
- unique workspaceId + authUserId; for v0.1 require one active membership per auth user. A server-side lookup rejects missing/inactive or ambiguous membership, no client-selected workspace.
- index on authUserId for session lookup.

### Product
- id, workspaceId FK, sku (uppercase normalized, 1–40 characters), name (1–120), optional description (max 500), optional category (stationery, kitchen, home or accessories), unitCostMinor, sellingPriceMinor, onHand, reorderThreshold, isActive, createdAt UTC, updatedAt UTC.
- unique workspaceId + sku (including archived records). Use normalized SKU, constrain characters (A–Z, 0–9, hyphen, underscore, period).
- onHand >= 0; threshold >= 0; prices >= 0. On hand is server-managed, never a product create/update input.
- index for workspace + status + name + id; SKU index provides SKU lookup. Add search index only after measuring need.
- no hard deletion in v0.1.

### Sale
- id, workspaceId FK, requestId (validated UUID text), requestFingerprint or canonical request record, createdByMembershipId FK, soldAt UTC, currencyCode, totalMinor, lineCount.
- unique workspaceId + requestId; index workspace + soldAt + id.
- immutable once committed; totalMinor == sum(line.lineTotalMinor). Server-generated timestamp. Do not store payment details.

### SaleLine
- id, workspaceId FK, saleId FK, productId FK, skuSnapshot, productNameSnapshot, quantity, unitPriceMinor, lineTotalMinor.
- one row per product per sale (unique saleId + productId); quantity > 0; price >= 0; lineTotalMinor == quantity × unitPriceMinor.
- price and text read from locked product at purchase; historical lines remain valid after edits.

### StockMovement
- id, workspaceId FK, productId FK, actorMembershipId FK, type enum receipt/adjustment/sale, quantityDelta, quantityBefore, quantityAfter, reason, saleId nullable FK, manualRequestId nullable (UUID), requestFingerprint nullable, createdAt UTC.
- receipt delta > 0; adjustment delta != 0, mandatory reason; sale delta < 0 and saleId present. Reject inconsistent nullability (manual movement has manualRequestId; sale movement has saleId).
- after == before + delta, before >= 0, after >= 0.
- unique workspace + manualRequestId for manual operations (PostgreSQL permits multiple NULL values for ordinary unique constraints). For sales unique saleId + productId if supported.
- index workspace + product + createdAt + id, for history.

## Initial numeric limits

Keep these centrally named server constants and mirror only UX hints on clients:
- max quantity per individual product in a request: 100,000; max aggregate stock: 1,000,000.
- min price = 0; max unit price = 100,000,000 paise (₹1,000,000); max total for a single sale = 1,000,000,000,000 paise (₹10 billion) and explicitly check before multiply/add.
- max distinct cart products = 50, max page size = 100, default 25; query length <= 120.
- all individual money and aggregate values sent to Flutter Web must remain within the exact integer range (2^53 - 1); dashboard/report aggregation must check bounds or use a documented exact decimal string representation if larger. Use a sufficiently wide database integer type; inspect generated mappings and reject lossy casts.
- no negative quantity, no caller-supplied stock, no decimal/floating currency math.

## Reporting

inventoryValueMinor = sum(unitCostMinor * onHand) for active rows in workspace (manager only).
lowStockCount = count(active products with onHand <= threshold).
revenueMinor = sum(Sale.totalMinor) filtered to the requested interval.
saleCount = count(Sales) in same filter.
For local dates use business timezone boundaries converted to an inclusive start / exclusive next-day end in UTC. Test midnight edges. Use a timezone library only if needed, justified in ADR; do not assume arbitrary offsets for future zones. Demo explicitly uses Asia/Kolkata.

## Synthetic seed

Fictional workspace: "Cedar & Finch Supply". Create 12–20 simple products spanning in-stock, low stock, out of stock; prices varied. Products start at zero; create stock movements and sales through the same domain services (or a seed-specific deterministic fixture writing consistent ledger records) to maintain invariants. Fixed seed data means deterministic screenshot/demo; choose seeded dates relative to demo date or documented fixed date. Seed must be dev-only, repeat-safe and work after applying migrations. Never seed or reset production.

Use documented auth module provisioning; no literal password in code or Git. During setup generate/store test credentials locally or prompt for them. Test fixtures use isolated DB and auth sessions.

## Migration acceptance

Review generated migration SQL for unique indexes, FK, integer width and checks. If a required constraint is missing, create a version-correct migration extension and test it against a fresh and migrated DB. Never edit already-applied migration in shared environments. Back up before deployment; verify restoration separately.
