# Inventory App — Project Guide

## What we are building

**App name: Stockora** ("Track. Manage. Grow."). Logo source: `branding/stockora_logo.png`; launcher
icons in `android/app/src/main/res/mipmap-*` (navy #010D3E background) and `assets/images/app_icon.png`
were cut from it. Backups still carry the old internal id `shop-stock` so older files restore.

A simple, easy-to-use **inventory management app for a small retail shop**. The first example shop is a
**vessel store** (steel/aluminium utensils: tiffin boxes, plates, tumblers, cookers, etc.), but the app
should work for any small shop.

The shop owner should be able to:

1. Set up their shop details (shop name, owner, phone, address, GST no. — optional).
2. Add products, each with a **unique product code** and a name.
3. Record **purchases** (stock coming in): which product, how many, from which supplier, at what price, on what date.
4. Record **sales** (stock going out): which product, how many, at what price, on what date.
5. See **current stock** at a glance, with stock going up automatically on purchase and down automatically on sale.
6. Open any product and see its full history: when it was bought, from whom, at what price, when it was sold.
7. Get **insights**: what sells most, what is slow, how much was bought vs. sold over a date range, profit, low-stock alerts.

### Guiding principles

- **Easy to use.** The users are shop owners and staff, not tech people. Big clear buttons, few fields,
  sensible defaults (today's date pre-filled, last-used supplier remembered, etc.).
- **Clear picture on open.** The first screen answers "what do I have and how much?"
- **Stock is never typed in by hand after setup.** Stock = opening stock + purchases − sales (± adjustments).
  Every change to stock comes from a recorded transaction, so history always explains the current number.
- **Fast search everywhere.** Search by product code or product name (partial match, case-insensitive).

---

## Core concepts (domain model)

### Shop
| Field | Notes |
|---|---|
| name | Required. Shown in header and on any printed bill/report. |
| owner name, phone, address, GST no. | Optional. |
| currency | Default `₹` (INR). |

### Product
| Field | Notes |
|---|---|
| code | **Required, unique.** Check uniqueness case-insensitively and after trimming spaces (`TB-01` = `tb-01 `). Block save with a clear message if it already exists. Code cannot be changed once the product has transactions (or changes must keep history linked by internal id). |
| name | Required. e.g. "Tiffin Box". |
| size / variant | e.g. "3 tier", "500 ml", "10 inch". Optional. Same name with different size = different product with different code. |
| category | e.g. Tiffin, Plates, Cookers. Optional, used for filtering and reports. |
| stock unit | How stock is counted: `piece`, `set`, `dozen`, `kg`. |
| opening stock | Quantity already in the shop when the product is first added. |
| default selling price | Optional, pre-fills the sale form. |
| low-stock level | Optional. Show an alert when stock falls to or below this. |

Current stock is **calculated**, not stored as a free-edit field (it may be cached for speed, but the
transactions are the source of truth).

### Supplier
| Field | Notes |
|---|---|
| name | Required, unique. |
| phone, address, notes | Optional. |

### Purchase (stock in)
| Field | Notes |
|---|---|
| date | Required, defaults to today. |
| supplier | Required (pick existing or quick-add new). |
| product | Required (search by code/name). |
| quantity | Required, > 0, in the product's stock unit (e.g. 20 pieces). |
| price basis | `per piece` or `per kg` (vessels are often bought by weight). |
| weight (kg) | Needed only when price basis is per kg. |
| rate | Price per piece or per kg. |
| total cost | Auto-calculated (qty × rate, or weight × rate). Editable for rounding. |
| cost per unit | Derived: total cost ÷ quantity. Used for profit calculations. |
| bill / invoice no., notes | Optional. |

One supplier bill may contain many products → a purchase entry can have **multiple line items**.

### Sale (stock out)
| Field | Notes |
|---|---|
| date | Required, defaults to today. |
| product | Required (search by code/name). |
| quantity | Required, > 0, **cannot exceed current stock** (show available stock next to the field). |
| selling price | Per unit (or per kg), pre-filled from default selling price. |
| total | Auto-calculated, editable for discount/rounding. |
| customer name / phone | Optional. |
| bill no., notes | Optional. |

A single sale can have **multiple line items** (customer buys a tiffin box + 2 plates).

### Stock adjustment
For damage, loss, returns, or correcting a counting mistake. Has date, product, quantity (+/−), and a
required reason. Keeps the history honest instead of silently editing numbers.

---

## Business rules (must always hold)

1. Product code is unique (case-insensitive, trimmed).
2. Supplier name is unique.
3. Quantities are always positive in purchase/sale entries; direction comes from the entry type.
4. A sale (or a negative adjustment) can never take stock below zero.
5. Editing or deleting a past purchase/sale must recalculate stock and must be blocked if it would make
   stock negative at any point.
6. Every stock change is traceable to a dated transaction.
7. A product with transactions cannot be hard-deleted — it can be marked **inactive** (hidden from
   pickers, kept in history and reports).
8. Money values are stored as exact numbers (integer paise or decimal), never floating point.

---

## Screens / tabs

1. **Dashboard / Stock** (home) — list of all products: code, name, size, current stock, unit, low-stock badge.
   Search bar at top (code or name). Quick summary cards: total products, low-stock count, today's sales, this month's purchases.
2. **Products** — add / edit products, filter by category, mark inactive.
3. **Purchase** — record stock coming in (multi-line, supplier, date, price basis).
4. **Sale** — record stock going out (multi-line, shows available stock, blocks overselling).
5. **Product detail** — opened from any product row: current stock, average cost, last purchase price,
   full timeline of purchases (date, supplier, qty, rate) and sales (date, qty, price).
6. **Suppliers** — list, add/edit, and per-supplier purchase history.
7. **Reports / Insights** — date-range reports and charts (see Phase 5).
8. **Settings** — shop details, units, categories, backup/restore.

---

## Implementation phases

Build in order. Each phase must be usable on its own before moving to the next.

**Status (2026-12-18):** Phases 0–5 done. Phase 6 basics done (now v0.6.5): Tamil/English app labels,
backup & restore to a file, Excel/PDF report export, print/send sale bill, app lock (PIN + optional
fingerprint). The user chose these; other Phase 6 items are not wanted yet. Bottom tabs: Stock ·
Purchase · Sale · Reports · More (Suppliers, Backup, Stock adjustments, Shop details, App lock,
Language, Theme). Products are added from the Stock tab.
v0.6.2 (user's requests): optional product **Number** (`item_no`, the shop's own number, not unique,
searchable by exact match, printed in a "No." column on the bill); optional **Tamil shop name**
(`shop.name_ta`, printed below the English name on bills and reports); shop/supplier name and address
fields are multi-line (Enter = new line; use `Shop.oneLineName` for titles); the sale item sheet shows
the last purchase rate read-only (per kg or per piece as on the purchase bill).
v0.6.4: optional product **purchase price** (`cost_price_paise`, per stock unit). Shown on the sale
sheet and pre-fills the first purchase only while the product has no recorded purchase. It is
**not** used for average cost or profit (those still come from recorded purchases only).
v0.6.5: the sale sheet has an editable **Number** field below the selling price, filled from the
product. Adding or changing it there saves it on the product itself (`ProductRepository.setItemNo`).

**How costs and profit are calculated (keep consistent everywhere):**
- Average cost of a product = total purchase cost ÷ total quantity bought, over *all* purchases.
  Opening stock has no cost; a product never bought in the app has no known cost.
- Profit for a period = sales value − quantity sold × average cost. Sales of products with no
  known cost are left out of profit and shown separately ("Excludes ₹X with no cost").
- Stock value = current stock × average cost (products without cost are counted, not valued).
- Charts follow the dataviz rules: single hue for single series, thin rounded bars, 2px lines,
  8px markers, tap shows the value, text never in the series colour.

### Phase 0 — Foundation
- Choose and set up the tech stack (see "Tech stack" below), project structure, linting, tests.
- Database schema for Shop, Product, Supplier, Purchase (+ lines), Sale (+ lines), Adjustment.
- Basic app shell with navigation tabs.

**Done when:** the app runs locally with empty tabs and the database is created.

### Phase 1 — Shop setup & product catalogue
- First-run screen to enter shop details; editable later in Settings.
- Add / edit products with unique-code validation (inline error: "Code TB-01 already used by Tiffin Box 3 tier").
- Opening stock on product creation.
- Stock list on the home screen, search by code or name.
- Categories and units (seed: piece, set, dozen, kg).

**Done when:** an owner can set up the shop, add products, and find any product by code or name.

### Phase 2 — Suppliers & purchases (stock in)
- Supplier list, add / edit, quick-add from purchase form.
- Purchase entry: date, supplier, multiple product lines, qty, per-piece or per-kg pricing, auto totals.
- Stock increases automatically.
- Purchase history list (filter by date, supplier, product); edit/delete with stock recalculation.

**Done when:** recording "20 Tiffin Boxes from Sri Murugan Steels at ₹180/piece on 10 Dec" raises stock by 20 and shows in history.

### Phase 3 — Sales (stock out)
- Sale entry: date, multiple product lines, qty, price, optional customer.
- Shows available stock; blocks selling more than available.
- Stock decreases automatically.
- Sales history list (filter by date, product); edit/delete with stock recalculation.
- Stock adjustments with reason.

**Done when:** selling 2 Tiffin Boxes reduces stock from 20 to 18, and overselling is refused.

### Phase 4 — Product detail & dashboard
- Product detail page: current stock, average cost, last purchase price & supplier, timeline of all
  purchases, sales and adjustments with dates.
- Dashboard summary cards: low-stock items, today's / this month's sales and purchases.
- Low-stock alerts.

**Done when:** opening any product clearly shows where it came from, at what price, and when it was sold.

### Phase 5 — Insights & reports
- Date-range filter (today, this week, this month, custom).
- Purchased vs. sold per product (qty and value).
- **Top-selling products** and **slow-moving / not sold in N days** products.
- Profit per product and overall (sale price − average cost).
- Supplier-wise purchase totals and price trend per product (is the supplier rate going up?).
- Daily / monthly sales chart.
- Current stock value (qty × average cost).

**Done when:** the owner can answer "what sold most this month, what's not moving, and how much did I earn?"

### Phase 6 — Polish & extras (pick as needed)
- Export reports to Excel / PDF; print a simple sale bill with shop name.
- Backup & restore (file export / cloud).
- Barcode / QR label printing and scanning for product codes.
- Multiple users / staff login with roles (owner vs. staff).
- Customer records and credit (udhaar) tracking.
- Tamil app interface (switch in Settings), and optionally English + Tamil name fields with a translation suggestion.

---

## Tech stack

**Decided (2026-12-16):**

- **Platform:** Android mobile app, built with **Flutter (Dart)**. Flutter 3.50 / Dart 3.14 and Android Studio are installed on the dev machine.
- **Storage:** on-device SQLite database. Fully offline; no server, no login. Optional app lock:
  4-digit PIN (salted SHA-256 in `settings`, never in backups) and fingerprint via `local_auth`;
  "Forgot PIN" falls back to the phone's own screen lock.
- **Navigation:** bottom tabs: Stock · Purchase · Sale · Reports · More (Suppliers, Settings).
- **Language:** app labels in **English or Tamil** (switch in More). Only labels change; names the
  user types are stored and shown exactly as typed (no translation). All UI strings live in
  `lib/l10n/app_en.arb` + `app_ta.arb` (keep keys in both; `flutter gen-l10n` regenerates the
  committed `app_localizations*.dart`). Messages with several values take their arguments in
  **alphabetical order of placeholder name**, not text order; `test/language_test.dart` checks each.
- **Tests:** unit tests for stock calculation and business rules are mandatory. These are the parts
  that must never be wrong.

### Commands

```sh
flutter pub get                 # install packages
flutter analyze                 # lint (must be clean)
flutter test -j 1               # unit tests (sqflite_common_ffi, in-memory DB); -j 1 on this low-memory machine
flutter run                     # run on connected phone / emulator
flutter build apk --release     # build/app/outputs/flutter-apk/app-release.apk
```

**Release signing (since 2026-12-18):** release builds are signed with the permanent Stockora key,
`C:\Users\User\stockora-keys\stockora-release.jks` (alias `stockora`). `android/key.properties`
(git-ignored) holds the path and password; a copy sits next to the keystore. A release build fails
if the file is missing. Never replace this key: phones only accept updates signed with it.
Android application ID: **`com.tsverse.inventory`** (also permanent; `MainActivity` lives in that package).

### Code layout

- `lib/core/` money (int paise), qty (int milli-units), dates ('yyyy-MM-dd'), theme
- `lib/data/` `database.dart` (schema), `models.dart`, one repository per area
- `lib/state/app_store.dart` ChangeNotifier holding repositories, theme, and a `revision` counter bumped on every write
- `lib/ui/` screens per tab (`stock/`, `purchase/`, `sale/`, `more/`), lock screen in `lock/`, shared widgets in `widgets/`
- `lib/export/` Excel report, PDF report and sale bill. PDF pages are Flutter widgets rendered to images
  (`page_render.dart`) because the `pdf` package cannot shape Tamil.
- `lib/l10n/` ARB files and `l10n.dart` helpers (`context.l10n`, unit/reason labels)
- Errors: `AppException((t) => t.errX(...))` holds a message builder; show it with `errorText(l, e)`.
- Material comes from the `material_ui` package (`import 'package:material_ui/material_ui.dart'`), not `package:flutter/material.dart`.

### Git

Remote: https://github.com/thamaraiselvank/Inventory_App.git (branch `main`). Commit per feature, push at the end of each phase.

---

## Working notes for Claude

- Keep the UI simple; prefer fewer fields with smart defaults over many options.
- All stock logic lives in one place (a stock/ledger module) — never adjust stock directly from UI code.
- Write tests for every business rule above before marking a phase done.
- When unsure about shop workflow (units, pricing by weight, billing), ask the user rather than guess.
