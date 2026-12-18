# Product requirements — Stockroom v0.1

## Purpose

A fictional small retailer needs a simple, reliable way to track stock, record sales and identify items to replenish without relying on spreadsheets. Stockroom demonstrates implementation of a real business workflow and robust application engineering, not a comprehensive accounting or point-of-sale system.

## Audience

- Manager: administer inventory and prices, receive or adjust quantities, inspect activity and export reports.
- Staff: view catalog and current quantities, record sales, and view permitted dashboard and sale history.
- Portfolio reviewer: run a reproducible demo with synthetic data and understand key technical decisions.

## Scope

Single business in the seeded demo, single location and one currency (INR). Model workspace membership and enforce workspace filtering so the architecture does not accidentally disclose another workspace's data. No tenant switching or public onboarding UI in v0.1. One active workspace per authenticated user for this release.

### FR-01 Authentication and roles
- Sign in and sign out using the version-appropriate Serverpod authentication module.
- Resolve current workspace and membership server-side. Deny inactive or absent membership.
- Display permitted navigation; permission checks also apply directly to backend calls.
- Provision demo users through a documented private development procedure; authentication secrets outside Git. Do not build a custom password store.

### FR-02 Dashboard
- Show inventory value (unit cost × on-hand), low-stock count (active products with on-hand <= threshold), sales revenue and sale count for today, recent sales, and low-stock items.
- Use server-computed values from real seeded or entered data, not static UI numbers.
- Show date/time and status consistently, use the configured store timezone (Asia/Kolkata for demo). Apply UTC storage and convert reporting boundaries on the server.
- Use independent loading/empty/error states; retry failed data requests.

### FR-03 Product catalog
- Search by name or SKU, paginate, filter active/archived and low-stock.
- Display name, SKU, on-hand quantity, unit cost, selling price, reorder threshold, and status.
- Manager can create and edit products; SKU uniqueness is case-insensitive within workspace and normalized to uppercase; all input validated server-side.
- New products start at zero stock; receiving is a separate audited operation.
- Archive products instead of hard-deleting them; keep historical sales and movements. Archived products cannot be sold, received or adjusted. Manager may archive only when on-hand is zero. Restoring is optional.
- Staff can view catalog but cost fields are manager-only (separate DTO or server-side projection).

### FR-04 Stock management
- Manager can receive stock (positive units) or adjust by a signed delta with a required reason.
- Every successful stock mutation creates an immutable movement with before/after quantities, actor and timestamp.
- Reject zero quantity, invalid reason, negative resulting stock, overflow and inactive products.
- Stock movement history supports product/date filters and pagination, manager only.

### FR-05 Sales
- Manager and staff can fill a cart with active products and quantities, preview the expected total, then confirm.
- Server reads current prices and locks rows, calculates totals and deducts all inventory atomically. Any failure rolls back the entire sale.
- Treat a stale quoted price as a conflict: return a safe domain error, refresh price and ask the user to confirm again. Never accept arbitrary totals.
- A client-generated unique request ID makes repeated submission safe; a duplicate matching request returns the original completed sale without deducting stock again. Reusing the ID for a different cart is a conflict.
- Record sale and sale lines including snapshot SKU/name/price and stock movements. No payment handling or card information.
- Display a receipt-like detail and history; no editing/deleting fulfilled sales. Refund/void workflows deferred.

### FR-06 Reports
- Manager selects an inclusive local date range (bounded to 90 days), sees revenue, sale count and list of sales.
- Export a CSV of filtered sales with ID, UTC timestamp, local timestamp, currency, line count and total; guard against CSV formula injection and preserve numeric precision.
- Generate CSV from authorized, bounded rows; no report file containing secrets. Staff can view permitted sale history, not export a report or see cost-related analytics.

## Role matrix

| Action | Manager | Staff |
| --- | --- | --- |
| View product and stock count | Yes | Yes |
| See cost / inventory value | Yes | No |
| Create/edit/archive product | Yes | No |
| Receive/adjust stock and view movement history | Yes | No |
| Record sale / view sales history | Yes | Yes |
| See permitted dashboard | Yes | Yes |
| Export sales report | Yes | No |

## Nonfunctional requirements

- Responsive web-first UI: 360px, 768px, 1280px and wide desktop; keyboard accessibility, labels, touch targets, clear errors and contrast.
- Zero silent stock corruption under normal and concurrent requests.
- Repeatable local setup, migration and seed workflows.
- PostgreSQL and service endpoints private by default. Demo hosting behind authenticated network or access control initially.
- Support test and dev with separate database data; no destructive operations on existing volumes.
- No paid APIs, membership, cloud services or third-party images required.

## Out of scope

Payments, taxes/accounting, billing, purchase orders, suppliers, barcode scanning, integrations, multiple locations, public tenant administration, external identity integrations, offline-sync, real-time subscriptions, custom roles, PDFs, refunds and production SLAs.

## Definition of success

A reviewer can sign in with a locally provisioned synthetic account, create a product, receive five units, sell two units, see three units remaining and read the linked audit activity. An attempted oversell produces a meaningful error and changes nothing. The application can be executed from documented instructions; tests verify data integrity, authorization and major UI states.
