# Stockroom demo script · 75 seconds

Use the isolated local development setup from [SETUP.md](SETUP.md), a fresh browser profile, and only the synthetic Cedar & Finch Supply workspace. Avoid showing password files, browser devtools, local file paths, tokens, or logs. Keep the cursor deliberate and zoom at 100%.

| Time | Scene and interaction | Suggested caption |
| --- | --- | --- |
| 0–10s | Open the manager dashboard. Point out today's revenue and sales, stock value, revenue trend, and low-stock alerts. | “A compact operating view for a small retailer.” |
| 10–18s | Open Products, search/select a fictional product, show its SKU, selling price and on-hand count. | “Manage a searchable catalog with role-aware data.” |
| 18–30s | Open Inventory → Receive stock, choose the same product, enter a small quantity and confirm. Briefly show the successful movement/history. | “Stock changes are recorded as auditable movements.” |
| 30–45s | Open Sales as staff, add the product, review the cart, and confirm. | “Checkout uses server-validated prices and availability.” |
| 45–53s | Open the completed receipt, then return to Products or Inventory to show the updated balance and sale movement. | “The receipt and inventory update come from one committed operation.” |
| 53–64s | Switch to manager, open Reports, set a short date range, show the summary and transactions, and click Export CSV. | “Managers can inspect filtered sales and export CSV.” |
| 64–75s | Resize to 360 × 850 or use a mobile browser viewport; show dashboard, then checkout layout. | “The same workflows adapt to a narrow screen.” |

## Recording setup

1. Start from a fresh disposable checkout following [SETUP.md](SETUP.md), complete migrations and all three supplemental SQL scripts, provision random manager/staff passwords, and seed the fictional products and run the optional portfolio week. Use Bamboo spatula, receive 12 and sell one. Prepare separate manager and staff browser profiles off camera.
2. Keep the browser and API local. Do not use a production database or a shared demo account. Create only a few synthetic movements/sales for the recording.
3. Use OBS Studio or the desktop recorder available on the host. Record a 1440 × 900 browser window at 30 fps; use a 360 × 850 browser device viewport for the mobile scene. Capture system audio only if narration is intended.
4. Hide desktop notifications and unrelated windows. Use captions above if narration is not desired. Do not display the credential setup JSON, cookies, network headers, server logs, or browser profile path.
5. Stop before the browser downloads area reveals a local username or path. If showing the CSV, open only its synthetic contents in a neutral editor and crop surrounding desktop details.
6. Review the full recording and audio before sharing. Save locally; no video was captured or uploaded as part of M4.2.

This script demonstrates real app interactions. The repository currently includes screenshot evidence, not a video artifact.
