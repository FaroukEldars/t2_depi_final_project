# Vendora ERP System (`vendoraappv1`)

**Vendora ERP System** is an Arabic, right-to-left (RTL) Retail and Inventory Management mobile application built with **Flutter** and **Dart** (`v1.0.0+1`) as a graduation project under **Digital Egypt Pioneers (ITC)**. It connects to a remote REST API over HTTPS (`https://vendoraerp.runasp.net/api`) using JSON payloads, unifying core retail operations—products, categories, suppliers, purchases, stock adjustments, point of sale (POS), reporting, and PDF invoices—behind four role-specific dashboards.

> **Note:** This repository documents and implements the Flutter client application. Backend implementation details, database schema/ERD, and manual test execution results are outside the scope of the supplied client documentation.

---

## ✨ Key Features

- **Authentication & Role-Based Access Control (RBAC)**
  - Animated splash screen, 3-page onboarding flow (`hasSeenOnboarding` persisted via `SharedPreferences`), and email/password login (`POST /Auth/login`).
  - Session persistence (`token` and `role`) in `FlutterSecureStorage` with automatic session restore on launch and automatic logout/redirect on HTTP `401` or missing token.
  - Four role-specific dashboards and navigation flows based on the role returned by the API:
    - **Admin (`Admin`)**: Dashboard performance summary (sales today, sales this month, inventory value, low-stock count), user listing & registration (`GET /Auth/users`, `POST /Auth/register`), low-stock report (threshold `<= 10`), and access to operational modules.
    - **Inventory Manager (`Inventory Manager`)**: Products and categories management (list with paging, add, delete), signed stock adjustments (`+` / `-` non-zero integer with mandatory reason), stock movement history, and inventory report.
    - **Purchase Manager (`Purchase Manager`)**: Supplier management (list, add, delete), purchase creation (supplier, product, quantity, unit cost), and paged purchase history.
    - **Sales Employee (`Sales Employee`)**: Point of Sale (POS) with search, stock-aware cart, Cash/Card payment selection, invoice generation, and date-filterable sales history with sale details.
- **Point of Sale (POS) & PDF Invoices**
  - Real-time stock checks preventing out-of-stock additions or exceeding available stock in the cart.
  - Automatic invoice dialog after checkout (`SaleInvoiceDialog`) rendering an A4 RTL PDF using the **Cairo** font with **Print**, **Share**, and **Save** (with Android storage permission handling) actions.
- **Arabic RTL UI & Visual Identity**
  - Material Design 3 light theme (`ar_AE`, `TextDirection.rtl`) with bundled **Cairo** font weights (`400`, `600`, `700`, `900`) and Vendora brand colors (`#006194` Dark Blue, `#00A9F4` Primary Blue, `#FD761A` Orange).

---

## 🛠️ Tech Stack & Dependencies

- **Framework & Language:** Flutter, Dart (SDK constraint `^3.14.2`), Android entry point with Kotlin (`MainActivity`) and Gradle Kotlin scripts (`.kts`)
- **Networking & Storage:**
  - `http` (`^1.6.0`) & `dart:convert`
  - `flutter_secure_storage` (`^11.2.0`)
  - `shared_preferences` (`^2.5.6`)
- **PDF, Printing & Sharing:**
  - `pdf` (`^3.11.1`)
  - `printing` (`^5.13.1`)
  - `share_plus` (`^13.3.1`)
  - `path_provider` (`^2.1.4`)
  - `permission_handler` (`^11.3.1`)
- **UI & Localization:**
  - `material_ui` (`^1.1.0`), `flutter_localizations`, `cupertino_icons`
  - Dev dependencies: `flutter_lints`, `flutter_launcher_icons`

---

## 🏗️ Architecture & Project Structure

The client follows a feature-oriented structure under `lib/` (38 Dart files, ~11,500 lines) with a separation between UI screens, domain service classes (`AuthService`, `ReportsService`, `InventoryService`, `PurchaseService`, `SalesService`), and a shared `CoreApiService` that injects `Authorization: Bearer <token>` headers, decodes JWT payload claims for display, and handles errors (`401`, `403`, `404`, and server messages).

```text
lib/
├── main.dart                     # App entry point, RTL Directionality, ar_AE locale, light theme, navigatorKey
├── core/
│   ├── api_config.dart           # Base API URL (https://vendoraerp.runasp.net/api)
│   ├── models/
│   │   └── paged_response.dart   # Supports paged objects and plain JSON lists
│   ├── services/
│   │   └── core_api_service.dart # Authenticated GET/POST/DELETE client, error & 401 handling, JWT display claims
│   ├── theme/                    # AppColors, AppTheme, ThemeController, ThemeScope
│   └── widgets/
│       └── paginated_list_view.dart
└── features/
    ├── splash/
    │   └── splash_screen.dart    # Animated logo & startup/role routing
    ├── onboarding/
    │   └── onboarding.dart       # 3-page onboarding flow
    ├── auth/                     # login_screen, auth_wrapper, auth_service, login_response
    └── roles/
        ├── admin/                # admin_dashboard, users_screen, low_stock_screen, reports_service
        ├── inventory/            # inventory_dashboard, products_screen, categories_screen,
        │                         # adjust_stock_screen, stock_movements_screen, inventory_report_screen, inventory_service
        ├── purchase/             # purchase_dashboard, suppliers_screen, make_purchase_screen,
        │                         # purchases_list_screen, purchase_service
        ├── sales/                # sales_dashboard, pos_screen, sales_history_screen,
        │                         # sale_invoice_dialog, sales_service
        └── shared/               # profile_settings_screen, welcome_user_card
```

---

## 🔌 API Endpoints Overview

Base URL: `https://vendoraerp.runasp.net/api`  
Interactive Swagger docs: `https://vendoraerp.runasp.net/swagger/index.html`

| Module           | Endpoints Used                                                                                                          | Notes                                                                            |
| :--------------- | :---------------------------------------------------------------------------------------------------------------------- | :------------------------------------------------------------------------------- |
| **Auth & Users** | `POST /Auth/login`, `GET /Auth/users`, `POST /Auth/register`                                                            | Login stores `token` & `role`; Admin lists and creates users                     |
| **Products**     | `GET /Products?pageNumber&pageSize`, `POST /Products`, `DELETE /Products/{id}`                                          | Paged list; also requests `page=1, size=100` in POS, purchase & stock adjustment |
| **Categories**   | `GET /Categories`, `POST /Categories`, `DELETE /Categories/{id}`                                                        | Name + optional description                                                      |
| **Suppliers**    | `GET /Suppliers`, `POST /Suppliers`, `DELETE /Suppliers/{id}`                                                           | Name + optional phone & email                                                    |
| **Purchases**    | `GET /Purchases?pageNumber&pageSize`, `POST /Purchases`                                                                 | Single supplier & product with `quantity` and `unitCost`                         |
| **Inventory**    | `GET /Inventory/report`, `GET /Inventory/movements`, `POST /Inventory/adjust`                                           | Paged report/movements; signed non-zero `quantity` + `reason`                    |
| **Sales**        | `POST /Sales`, `GET /Sales/{id}`                                                                                        | `paymentMethod` (`Cash` / `Card`) + `items[{productId, quantity}]`               |
| **Reports**      | `GET /Reports/dashboard-summary`, `GET /Reports/low-stock?threshold=10`, `GET /Reports/sales-history?startDate&endDate` | Optional `startDate` & `endDate` (`yyyy-MM-dd`)                                  |

---

## 🚀 Getting Started

### Prerequisites

- Flutter & Dart SDK matching constraint `^3.14.2`
- Android toolchain / device or emulator (the supplied project archive includes the `android/` platform folder, package `com.example.vendoraappv1`, label `VendoraERP`)

### Installation & Run

```bash
git clone https://github.com/FaroukEldars/t2_depi_final_project.git
cd t2_depi_final_project
flutter pub get
flutter run
```

---

## ⚠️ Current Limitations & Future Work

### Known Limitations in Current Build

- **No Edit/Delete on Some Entities:** Products, categories, and suppliers support add, list, and delete (no edit); users can be listed and created (no edit/delete). No `PUT` or `PATCH` calls are used in `CoreApiService`.
- **Single-Item Purchase & Simulated Card Option:** Each purchase records one product per supplier; selecting `Card` at checkout records the payment method without external payment-gateway integration.
- **Catalogue Page Size Cap:** POS, purchase creation, and stock adjustment load up to `100` products (`page=1, size=100`).
- **Fixed Threshold & Theme:** Low-stock threshold is fixed at `10` in the client, invoice header uses `"Vendora Store"` with A4 PDF output, and the UI is locked to light mode.
- **Session & Testing:** No token-refresh mechanism (requires re-login on expiry/401), and no automated test suite is present in the project yet.

### Planned Future Enhancements

- Editing support for products, categories, suppliers, and users
- Push notifications for low-stock alerts, returns & refunds workflow, and barcode scanning
- Thermal-printer support and custom receipt branding
- Dark mode support, cloud backup, token refresh, and expanded analytics (such as profit and top-selling products)
- Automated unit, widget, and integration tests

---

## 👥 Project Team & Supervisor

- **Supervisor:** Eng. Sara Yasser
- **Team Members:**
  - Ahmed Adel Ibrahim El Ashhat
  - Farouk Ebrahim Mohamed El Dars
  - Elham Adel El Sayed El Batanouny
  - Safia Mohamed El Sayed Moussa
  - Mariam Mohamed Hassan El Ashqar
  - Asmaa Zakaria Omar El Khayat

## 🔗 Links & References

- **Repository:** [https://github.com/FaroukEldars/t2_depi_final_project](https://github.com/FaroukEldars/t2_depi_final_project)
- **API Swagger:** [https://vendoraerp.runasp.net/swagger/index.html](https://vendoraerp.runasp.net/swagger/index.html)
- **Flutter Docs:** [https://docs.flutter.dev](https://docs.flutter.dev)
- **Dart Docs:** [https://dart.dev/guides](https://dart.dev/guides)
- **Material Design 3:** [https://m3.material.io](https://m3.material.io)
