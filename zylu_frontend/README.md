# Zylu Frontend — Offline-First Employee Management (Flutter)

A production-grade, **offline-first Flutter Employee Management app** built with **Clean Architecture**, **GetX**, **SQLite local persistence (`sqflite`)**, **two-way Last-Write-Wins (LWW) + tombstone conflict resolution**, **smart exponential backoff retries**, **`compute()` isolate JSON decoding**, **TTL caching**, **multi-theme (`System / Light / Dark`)**, and **5 Indian languages**.

> **Live Backend:** `https://zylu-backend.onrender.com/api/v1` · **Health:** https://zylu-backend.onrender.com/api/v1/health  
> **Monorepo:** https://github.com/dharambudh1/zylu · **Frontend:** https://github.com/dharambudh1/zylu/tree/main/zylu_frontend · **Backend:** https://github.com/dharambudh1/zylu/tree/main/zylu_backend  
> **Docs & Artifacts:** [Implementation Plan](../docs/IMPLEMENTATION_PLAN.md) · [Walkthrough](../docs/WALKTHROUGH.md) · [Spec](../SPEC.md) · [Hosting & Security](../docs/HOSTING_AND_SECURITY.md) · [Postman Collection](../postman/Zylu_Employee_Management.postman_collection.json) · [Backend README](../zylu_backend/README.md)

---

## Phone Screenshots

### Android (Universal Release APK · `emulator-5554`)

| 1. Login | 2. Dashboard | 3. View Profile | 4. Add Employee | 5. Edit Employee | 6. Delete Confirm | 7. Settings |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| <img src="../assets/screenshots/android/01_login.png" width="110" alt="Android Login" /> | <img src="../assets/screenshots/android/02_dashboard.png" width="110" alt="Android Dashboard" /> | <img src="../assets/screenshots/android/03_view_employee.png" width="110" alt="Android View Employee" /> | <img src="../assets/screenshots/android/04_add_employee.png" width="110" alt="Android Add Employee" /> | <img src="../assets/screenshots/android/05_edit_employee.png" width="110" alt="Android Edit Employee" /> | <img src="../assets/screenshots/android/06_delete_employee.png" width="110" alt="Android Delete Confirm" /> | <img src="../assets/screenshots/android/07_settings.png" width="110" alt="Android Settings" /> |

### iOS (`iPhone 18 Pro · iOS 27.2`)

| 1. Login | 2. Dashboard | 3. View Profile | 4. Add Employee | 5. Edit Employee | 6. Delete Confirm | 7. Settings |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| <img src="../assets/screenshots/ios/01_login.png" width="110" alt="iOS Login" /> | <img src="../assets/screenshots/ios/02_dashboard.png" width="110" alt="iOS Dashboard" /> | <img src="../assets/screenshots/ios/03_view_employee.png" width="110" alt="iOS View Employee" /> | <img src="../assets/screenshots/ios/04_add_employee.png" width="110" alt="iOS Add Employee" /> | <img src="../assets/screenshots/ios/05_edit_employee.png" width="110" alt="iOS Edit Employee" /> | <img src="../assets/screenshots/ios/06_delete_employee.png" width="110" alt="iOS Delete Confirm" /> | <img src="../assets/screenshots/ios/07_settings.png" width="110" alt="iOS Settings" /> |

## APK Download

| Build | Download | Architectures | Notes |
| --- | --- | --- | --- |
| **Universal Release APK** | [zylu-universal.apk](../assets/releases/zylu-universal.apk) | `armeabi-v7a`, `arm64-v8a`, `x86_64` | Connects directly to live Render HTTPS API (`~58 MB`) |

---

## 1. Version Information & Required Tooling

| Component | Version |
| --- | --- |
| **App Version** | `1.0.0+1` |
| **Flutter SDK** | **`>= 3.50.0`** (verified on `3.50.0 stable`) |
| **Dart SDK** | **`^3.14.0`** |
| **State / DI / Routing** | `get: ^4.7.3` |
| **Local Database** | `sqflite: ^2.4.1` (`sqflite_common_ffi: ^2.4.7` for desktop/tests) |
| **HTTP Client** | `dio: ^5.9.2` |
| **Secure Storage** | `flutter_secure_storage: ^11.2.0` (Keychain / Keystore) |
| **Icons** | `hugeicons: ^4.5.0` |
| **Notifications** | `alert_info: ^0.0.8` |
| **Connectivity** | `connectivity_plus: ^7.3.2` |
| **Localization & Dates** | `intl: ^0.20.3` |
| **UUID Generation** | `uuid: ^4.7.0` |
| **Linting** | `flutter_lints: ^6.0.0` (strict — **0 errors, 0 warnings, 0 infos**) |
| **Android** | API 21+, Java 17 (`INTERNET` & `ACCESS_NETWORK_STATE` enabled in `main`) |
| **iOS** | macOS, Xcode, CocoaPods (ATS HTTPS enabled; `NSAllowsLocalNetworking` for dev) |

---

## 2. How to Run

### Quick Start (Live HTTPS Backend — Default)

```bash
cd zylu_frontend
flutter pub get
flutter run
```

By default, [`AppConfig`](lib/core/config/app_config.dart) connects to **`https://zylu-backend.onrender.com/api/v1`**.

### Local Backend Override

```bash
# iOS Simulator / macOS:
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1

# Android Emulator:
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

### Optional TLS Certificate Pinning

```bash
flutter run \
  --dart-define=API_BASE_URL=https://zylu-backend.onrender.com/api/v1 \
  --dart-define=SSL_PIN_SHA256=<sha256-leaf-or-spki-fingerprint>
```

### Demo Seeded Credentials

| Field | Value |
| --- | --- |
| **Email** | `admin@zylu.local` |
| **Password** | `Password@123` |

### Build Universal Release APK

```bash
flutter build apk --release
# Output: build/app/outputs/flutter-apk/app-release.apk (armeabi-v7a, arm64-v8a, x86_64)
```

### Verify Code Quality & Tests

```bash
dart format --output=none --set-exit-if-changed lib test
flutter analyze                        # 0 errors, 0 warnings, 0 infos
flutter test                           # 27/27 tests passing
bash ../scripts/verify_all.sh --loc-only  # Every authored file <= 200 LOC
```

---

## 3. How It Works — Flow Diagrams

### 1. Offline-First Write, Sync & Exponential Backoff Flow

```mermaid
flowchart TD
    A["User adds / edits / soft-deletes / restores employee"] --> B["Validate & .trim() every field"]
    B --> C["Persist locally FIRST in SQLite + Outbox"]
    C --> D["Invalidate TTL cache & update reactive GetX UI"]
    D --> E{"In-flight lock acquired?"}
    E -- "No (deduped)" --> F["Skip duplicate request"]
    E -- "Yes" --> G{"Network available? (Auto / Online / Flaky / Offline)"}
    G -- "No / Transient 5xx" --> H["Mark FAILED, increment retryCount"]
    H --> I["Compute delay: min(cap, base * 2^attempt) + jitter"]
    I --> J["Save nextRetryAt & show SyncStatusBadge"]
    J --> K{"attempts < maxAttempts?"}
    K -- "Yes" --> L["Schedule automatic retry timer"]
    L --> E
    K -- "No" --> M["Await manual Retry or network recovery"]
    G -- "429 Too Many Requests" --> N["Honor Retry-After header & reschedule"]
    G -- "422 Validation Error" --> O["Stop retries & surface server field errors"]
    G -- "401 Unauthorized" --> P["Pause sync (keep offline queue intact) & prompt re-login"]
    G -- "200 / 201 OK" --> Q["Confirm server payload, mark SYNCED & clear retry state"]
```

### 2. Two-Way Conflict Resolution (LWW + Tombstone Tie-Break)

```mermaid
flowchart LR
    L["Local Employee"] --> C{"local.needsSync?"}
    R["Remote Employee"] --> C
    C -- "No" --> N{"remote.updatedAt > local.updatedAt?"}
    N -- "Yes" --> AR["Accept Remote"]
    N -- "No" --> KL["Keep Local"]
    C -- "Yes" --> T{"Compare UTC client_updated_at / updated_at"}
    T -- "remote newer" --> AR
    T -- "local newer" --> KL
    T -- "exact tie" --> D{"remote.isDeleted && !local.isDeleted?"}
    D -- "Yes" --> AR
    D -- "No" --> KL
```

### 3. Exact-Date >5-Year Highlight & Tenure Tier Flow

```mermaid
flowchart TD
    S["Employee Record"] --> E{"employment_status == active?"}
    E -- "No" --> NH["Standard Card · No Highlight"]
    E -- "Yes" --> D["Compare exact calendar dates (no rounded months, leap-year safe)"]
    D --> GT{"tenure > 5y 0m 0d strictly?"}
    GT -- "No (<= 5y exact)" --> NH
    GT -- "Yes (> 5y)" --> HL["Highlight Emerald Green + Trophy Badge"]
    HL --> T{"Determine Tier"}
    T -- ">5y to 8y" --> V["Veteran Trophy"]
    T -- ">8y to 12y" --> P["Pillar Trophy"]
    T -- ">12y" --> L["Legend Trophy (Gold)"]
```

---

## 4. Architecture & Folder Structure

Strictly follows **Clean Architecture** with **GetX** for state management, dependency injection, and routing. Every authored `.dart` file under `lib/` and `test/` is **`<= 200 LOC`**.

```text
zylu_frontend/lib/
├── core/
│   ├── cache/        # TtlCache (TTL expiration, hit/miss tracking, invalidation)
│   ├── config/       # AppConfig (default live Render URL + --dart-define overrides)
│   ├── l10n/         # TrKeys & 5 Indian locales (en_IN, hi_IN, te_IN, ta_IN, kn_IN)
│   ├── network/      # ApiClient (Dio), ApiError, ConnectivityService, RetryPolicy
│   ├── sync/         # BackgroundSyncCoordinator (AppLifecycleState.resumed flush)
│   ├── theme/        # ionio.ai-inspired Light & Dark tokens, AppTheme, AppTextStyles
│   └── utils/        # DateFormatter, FormValidators (.trim()), JsonParsers
├── domain/           # Pure Dart — zero Flutter/Dio/SQLite imports
│   ├── entities/     # Employee, EmployeeEnums, TenureInfo, EmployeeFilter, SyncStatus
│   ├── repositories/ # AuthRepository & EmployeeRepository contracts
│   └── services/     # EmployeeTenureCalculator & EmployeeConflictResolver
├── data/
│   ├── datasources/  # LocalDatabase, EmployeeDao, Auth/Employee remote datasources,
│   │                 # isolate JSON decoding (compute())
│   ├── models/       # EmployeeModel, UserModel, StatsModel (strict fromJson/toJson)
│   └── repositories/ # AuthRepositoryImpl, EmployeeRepositoryImpl + sync/pull helpers
└── presentation/
    ├── bindings/     # GetX DI bindings
    ├── controllers/  # Auth, Directory, EmployeeDetail, EmployeeForm, Sync, Theme, Locale
    ├── routes/       # AppRoutes & platform transitions (Cupertino on iOS)
    ├── screens/      # Login, Directory, EmployeeDetail, EmployeeForm, Settings
    └── widgets/      # DirectorySearchField, DirectoryStateView, EmployeeCard, TenureTrophyBadge,
                      # AutoSyncStatusPill, SyncStatusBadge, NetworkSimulatorBar, KpiStrip, FilterSortSheet
```

### Key Patterns Used
- **Repository Pattern** — decouples domain rules from Dio, SQLite, and Secure Storage.
- **Observer / Reactive Streams** — GetX `.obs` / `Obx` driving live KPI strip, list, and sync banners.
- **Policy / Strategy Pattern** — injectable `RetryPolicy` (exponential backoff, jitter, `Retry-After`).
- **Soft-Delete Tombstone Pattern** — offline deletions sync reliably without ghost resurrection.
- **Isolate Offloading** — `compute()` decodes paginated JSON lists off the UI thread.
- **TTL In-Memory Cache** — minimizes redundant SQLite/network reads with automatic invalidation on write.

---

## 5. Features & Specifications

### Core Employee Management
- **Full CRUD + Soft Delete Lifecycle:** View, Add, Edit, Soft Delete, Trash view, Restore, and Permanent Force Delete.
- **Server & Offline Pagination:** Seamless `Load More` pagination across both local SQLite and live Laravel API.
- **Debounced Search, Multi-Facet Filtering & Sorting:** Instant debounced search by name, code, designation, department, or email; quick filter tabs (`All`, `5+ Years`, `Active`, `Trash`); advanced filter sheet (status, type, work mode, department, sort field/direction).
- **Exact-Date >5-Year Highlight & Trophy Tiers:** Active employees strictly over 5 years (exact anniversary `5y 0m 0d` is **not** highlighted; Feb 29 leap-year safe) render in **Emerald green** with **Veteran / Pillar / Legend** trophy badges.
- **Strict Field Validation & `.trim()` Hygiene:** Every input is trimmed before validation, serialization, and API submission.

### Offline-First, Security & Performance
- **Local Source of Truth:** Instant reads/writes via SQLite (`sqflite`) even with zero signal.
- **Connection Mode (Sync Simulator):** Built-in `Auto / Online / Offline / Flaky` switcher to test offline queueing, retries, and recovery without toggling airplane mode.
- **Smart Error Handling:** `429 Retry-After`, transient `5xx` exponential backoff + jitter, `422` non-retryable stop, `409` LWW conflict merge, and `401` auth pause preserving unsynced mutations.
- **Lifecycle Background Sync:** Automatically flushes pending outbox mutations on `AppLifecycleState.resumed`.
- **Secure Auth Storage:** Sanctum bearer token lives solely in `flutter_secure_storage` (iOS Keychain / Android Keystore).

### UI, Design & Accessibility
- **Design System:** Minimalist ink/gold palette inspired by [ionio.ai](https://www.ionio.ai) + [Hugeicons](https://hugeicons.com) throughout.
- **Multi-Theme:** Live switching between **System**, **Light**, and **Dark** (persisted).
- **5 Indian Languages:** **English (`en_IN`)**, **Hindi (`hi_IN`)**, **Telugu (`te_IN`)**, **Tamil (`ta_IN`)**, and **Kannada (`kn_IN`)** (persisted).
- **Platform-Aware UX:**
  - Android: `edgeToEdge` + `SafeArea` supporting Gesture, 2-button, and 3-button bottom navigation.
  - iOS: explicit `<` back button + `Transition.cupertino` swipe navigation.
  - Global tap-outside keyboard dismissal on non-interactive surfaces.
  - Centered `DirectorySearchField` with locked `48px` height, `textAlignVertical: TextAlignVertical.center`, and matching icon constraints so hint, text, cursor, and icons never shift on focus or clear.
  - **Automatic Single-Flight Sync & Cold-Start Handling:** Auth-guarded sync (zero pre-login `401`s), instant non-blocking post-login sync (`unawaited` route nav), single-flight coalescing, single-batch SQLite `upsertAll` merge, stale-cursor recovery on empty DB, explicit **Loading / Error (Retry) / Empty** views, `75s`/`90s` timeouts + silent `/health` warm-up for Render free-tier spin-down, and `Auto` mode never stalls on flaky `connectivity_plus` reports.
  - Uniform `24px` chip & trophy badge heights and subtle `Hero` / `TweenAnimationBuilder` / `AnimatedContainer` motion.

---

## 6. Test Suite (`27/27 Passing`)

| Test File | What It Verifies |
| --- | --- |
| [`test/core/api_error_and_client_test.dart`](test/core/api_error_and_client_test.dart) | Error classification, `Retry-After` parsing, bearer injection, `401` callback |
| [`test/core/retry_policy_test.dart`](test/core/retry_policy_test.dart) | Exponential doubling, max-delay cap, bounded jitter, `Retry-After` override |
| [`test/core/validators_and_dates_test.dart`](test/core/validators_and_dates_test.dart) | Email, phone, HTTP/HTTPS URL validation, date & experience formatting |
| [`test/core/translations_parity_test.dart`](test/core/translations_parity_test.dart) | All 5 Indian languages define every `TrKeys` entry non-empty |
| [`test/core/new_features_test.dart`](test/core/new_features_test.dart) | `TtlCache`, `JsonParsers`, strict `FormValidators`, `compute()` isolate decode, `PlatformBackButton` |
| [`test/domain/employee_tenure_calculator_test.dart`](test/domain/employee_tenure_calculator_test.dart) | Exact 5-year boundary, Feb 29 leap year, relieving dates, month borrow, future dates |
| [`test/data/employee_model_and_dao_test.dart`](test/data/employee_model_and_dao_test.dart) | API JSON mapping, SQLite CRUD, search, filters, sort, pagination, stats |
| [`test/data/remote_and_pull_test.dart`](test/data/remote_and_pull_test.dart) | Auth datasource/repo login, restore, logout, delta pull & stats parsing |
| [`test/data/employee_pull_helper_test.dart`](test/data/employee_pull_helper_test.dart) | Stale `last_pulled_at` cursor ignored when local SQLite DB is empty |
| [`test/data/employee_repository_sync_test.dart`](test/data/employee_repository_sync_test.dart) | Offline queueing, `503`/`429` backoff, `422` stop, `401` pause, `409` merge, force delete |
| [`test/presentation/controllers_and_widgets_test.dart`](test/presentation/controllers_and_widgets_test.dart) | Theme/Locale persistence, form validation, `EmployeeCard` highlight/trophy, KPI & network bars |
| [`test/presentation/screens_and_sync_test.dart`](test/presentation/screens_and_sync_test.dart) | `BackgroundSyncCoordinator`, `EnumLabels`, `ConnectivityService`, Login/Directory/Detail/Settings renders |
