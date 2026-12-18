# M2.2 inventory study guide

## Start with these five files

Paths below are relative to `stockroom_flutter/lib/features/inventory/`.

1. [inventory_view.dart](../stockroom_flutter/lib/features/inventory/inventory_view.dart) shows how the shell's dependencies enter the screen, how dialogs open and when history refreshes.
2. [inventory_history_view_model.dart](../stockroom_flutter/lib/features/inventory/inventory_history_view_model.dart) shows page ownership, India date boundaries, label resolution and stale response handling.
3. [stock_form_view_model.dart](../stockroom_flutter/lib/features/inventory/stock_form_view_model.dart) separates receipt and adjustment validation from their shared submission and recovery lifecycle.
4. [inventory_repository.dart](../stockroom_flutter/lib/features/inventory/inventory_repository.dart) maps an immutable operation to generated commands and classifies failures.
5. [stock_service.dart](../stockroom_server/lib/src/stock/stock_service.dart) shows where authorization, replay checks, row locks and PostgreSQL writes actually happen.

The same Flutter directory contains the searchable `product_picker.dart`,
the shared dialog in `stock_form.dart`, the serialized command and in-memory
store in `pending_store.dart` and the tab storage adapter in `browser_store.dart`.
The app constructs repositories in `main.dart`. The shell supplies the verified
membership ID. Staff retain catalog access and cannot open Inventory. Session
changes replace the protected navigator, disposing transient views and dialogs.

## Follow a stock change

1. The picker uses ProductListViewModel and the generated product list through
   ProductRepository. Only active products are selectable for writes. The
   displayed stock is a snapshot and the preview is arithmetic on that snapshot.
2. StockForm calls the receipt or adjustment model. The model checks whole
   units, sign, magnitude and reason, saves a UUID and immutable payload, then
   notifies listeners that submission is in progress. ListenableBuilder redraws
   the dialog. The model also guards against repeated taps.
3. InventoryRepository calls the generated stock.receive or stock.adjust
   endpoint. Serverpod authenticates the session. In one transaction the
   service resolves active manager membership, validates input, checks the
   workspace request key and locks the scoped product. It checks for replay
   again after waiting, verifies the product is active and checks the balance.
   Product and movement writes commit together or roll back together.
4. A confirmed result identifies the original movement. The form separately
   fetches product.get for current stock, even after replay. A failed read
   leaves confirmation intact. Closing the dialog reloads history from page
   one with current filters. Opening Products creates a fresh list model and
   fetches the catalog again. Other open tabs require a refresh.

## List state and form state

History replaces a page of up to ten rows. Each load increments a revision,
clears stale rows and errors, and notifies listeners. Older responses and
responses arriving after disposal cannot replace current state. Each distinct
product ID on a page needs one additional lookup, in parallel. Names and SKUs
reflect today's catalog, including archived entries. Offset pages can shift
during concurrent inserts. No totals are inferred from them.

Dates are inclusive India calendar days converted to a half-open UTC interval
ending at midnight after the last selected day. This relies on the current
Asia/Kolkata workspace restriction. A type filter would require API support
to work across pages.

A form owns one operation. Its states are editing, sending, rejected, unknown
and confirmed. A server business rejection allows correction. A timeout could
follow a commit, so the form locks the payload. Review the pending operation
and explicitly retry it. This can execute the operation if the first attempt
never reached the server. A matching committed request returns the original
movement. An access denial on a retry cannot resolve the earlier outcome.
A different payload with the same ID is rejected by the server.

## Recovery limits

The direct dependencies uuid and web were already resolved in the workspace.
They provide UUIDv4 generation and typed browser storage without custom random
ID generation or JavaScript bindings. Web saves the request ID, product ID,
label, kind, delta and reason before sending. No credentials are saved by this
feature. Storage is scoped by browser origin, tab, API host and membership ID.
It survives ordinary reload and same-member sign-in. It is readable by scripts
on that origin, so keep sensitive details out of reasons. A blocked or corrupt
store prevents new writes. Native builds use process memory only.

Closing a tab, clearing storage or changing device may lose recovery data.
Independent tabs do not coordinate requests. If the saved operation is lost,
check history and reconcile with the manager before entering another change.
There is no automatic resubmission.

## Verify locally

Run the server and web client per [setup](SETUP.md). Use the fictional manager
to receive units, then record a signed adjustment with a reason. Compare the
preview, confirmation, filtered history and Products. These are persistent
writes. Do not repeat them merely to inspect the existing example.

The local Chrome check received five units of KIT-002 and adjusted by −2.
The adjustment response was dropped after processing. After reload, Review
request and Retry original request returned the same movement. PostgreSQL
showed two movements and three units on hand. [Screenshots](screenshots/m2.2/)
include the form previews and recovery state captured during this run.
