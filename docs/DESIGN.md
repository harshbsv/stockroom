# Design system — original web-first UI

## Brand

Stockroom is a focused inventory workspace. Use a contemporary, restrained visual style with readable dense data, clear hierarchy and useful actions. No third-party brand imitation, stock imagery or decorative marketing filler. Product name is provisional and may be changed following name/license checks.

Palette (Material 3 theme tokens):
- primary #0F766E (teal); foreground on primary #FFFFFF
- text #0F172A, secondary #475569
- surface #FFFFFF, alt #F8FAFC, border #CBD5E1
- dark mode optional after v0.1; initial desktop theme light with deep navy sidebar #111827
- success #15803D; warning #B45309; error #B91C1C. Pair status with text/icon, never color alone.
- Use platform-safe system font or bundled permissively licensed font if needed; consistent type scale 12/14/16/20/26/32. No remote font dependency by default.
- spacing scale 4, 8, 12, 16, 24, 32; radius 8–12. Buttons have meaningful labels; focus ring and disabled state.

## Responsive layout

- <600px: bottom or compact drawer navigation, one-column cards, product rows as accessible stacked cards, mobile sales cart in dedicated panel.
- 600–1023px: navigation rail, adaptive two-column grid; horizontal scrolling only for dense tables with clear affordance.
- >=1024px: permanent sidebar ~232px, main panel comfortable padding; dashboard 4 metric cards, chart/activity in two columns. Large tables use bounded pagination.
- Test 360px, 768px, 1280px, 1440px. No clipping, crowded action bars or tiny text. Keyboard traversal, semantics, adequate touch targets. Allow text scaling.

## Screens

1. Sign-in: app name, simple credential form, validation, disabled pending state, no faux company content. Show real auth errors safely.
2. Dashboard: date selection/as-of label, sales, sales count, low stock; manager sees inventory value, staff sees only permitted KPIs; recent sales and low stock lists. Optional simple trend visualization only if backed by data and time permits.
3. Products: search, status/low-stock chips, paginated table (name, SKU, selling price, stock, threshold, manager cost), role-appropriate add/edit action. Mobile shows accessible cards.
4. Product details/form: basic data, current stock read-only, manager receive/adjust buttons, inline validation. Explicit archive confirmation with server rule.
5. Stock operations: product selector/current quantity, delta, reason, before/after preview (server validates), submit and result; history table.
6. New sale: searchable product selection, cart rows and editable quantities, price/total preview, confirm; keep cart and stable request ID on retry, show stale prices/insufficient stock and re-confirm.
7. Sales history/detail: filtered rows and receipt-like item details, immutable completed state.
8. Reports: manager-only date filter, exact totals, bounded table, export CSV button with progress/error feedback.

## UI states and copy

Loading, no results, errors, success, empty state and insufficient-stock message are designed intentionally. Example: "Only 3 units remain. Reduce the quantity and try again." A failed search should offer Retry, not render fabricated results. Use skeletons sparingly; no spinner covering entire app for one component. Destructive/archive actions require explicit clear labeling.

## Screenshot deliverables (only from running software)

- Desktop dashboard with accurate KPIs, real seeded data.
- Desktop products list with search/filter and stock status.
- Product receiving or adjustment workflow.
- Sale checkout and result.
- Mobile inventory dashboard or product list.
- Optional report screenshot and passing CI evidence.

Capture 1440×900 or comparable 16:10 desktop and realistic mobile viewport. For Upwork export 1000×750 canvases with simple margins, avoid personal/contact information and client assets. Include readable UI, no clutter or fake data presented as a client result.
