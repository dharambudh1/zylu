# Zylu Employee Management

Full-stack **offline-first Employee Management** application built with **Laravel 13 (`^13.17`, PHP `^8.3` / `8.5.14`)** + **SQLite (WAL)** + **Sanctum** (`zylu_backend/`, `v1.0.0`) and **Flutter `>=3.50.0` (Dart `^3.14.0`)** + **GetX** + **Clean Architecture** + **offline-first SQLite** (`zylu_frontend/`, `v1.0.0+1`).

## Phone Screenshots

### Android (Universal Release APK · `emulator-5554`)

| 1. Login | 2. Dashboard | 3. View Profile | 4. Add Employee | 5. Edit Employee | 6. Delete Confirm | 7. Settings |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| <img src="assets/screenshots/android/01_login.png" width="110" alt="Android Login" /> | <img src="assets/screenshots/android/02_dashboard.png" width="110" alt="Android Dashboard" /> | <img src="assets/screenshots/android/03_view_employee.png" width="110" alt="Android View Employee" /> | <img src="assets/screenshots/android/04_add_employee.png" width="110" alt="Android Add Employee" /> | <img src="assets/screenshots/android/05_edit_employee.png" width="110" alt="Android Edit Employee" /> | <img src="assets/screenshots/android/06_delete_employee.png" width="110" alt="Android Delete Confirm" /> | <img src="assets/screenshots/android/07_settings.png" width="110" alt="Android Settings" /> |

### iOS (`iPhone 18 Pro · iOS 27.2`)

| 1. Login | 2. Dashboard | 3. View Profile | 4. Add Employee | 5. Edit Employee | 6. Delete Confirm | 7. Settings |
| :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| <img src="assets/screenshots/ios/01_login.png" width="110" alt="iOS Login" /> | <img src="assets/screenshots/ios/02_dashboard.png" width="110" alt="iOS Dashboard" /> | <img src="assets/screenshots/ios/03_view_employee.png" width="110" alt="iOS View Employee" /> | <img src="assets/screenshots/ios/04_add_employee.png" width="110" alt="iOS Add Employee" /> | <img src="assets/screenshots/ios/05_edit_employee.png" width="110" alt="iOS Edit Employee" /> | <img src="assets/screenshots/ios/06_delete_employee.png" width="110" alt="iOS Delete Confirm" /> | <img src="assets/screenshots/ios/07_settings.png" width="110" alt="iOS Settings" /> |

## Backend & Deployment Screenshots

| Render Live Deployment (`zylu-backend`) | Postman Collection & Live API (`200 OK`) |
| :---: | :---: |
| <img src="assets/screenshots/backend/render_deployment.png" width="420" alt="Render Deployment Dashboard" /> | <img src="assets/screenshots/backend/postman_collection.png" width="420" alt="Postman Collection Live Response" /> |

## APK Download

| Build | Download | Architectures | Notes |
| --- | --- | --- | --- |
| **Universal Release APK** | [zylu-universal.apk](assets/releases/zylu-universal.apk) | `armeabi-v7a`, `arm64-v8a`, `x86_64` | Connects directly to live Render HTTPS API (`~58 MB`) |

## Documentation, Specs & Artifacts

| Document | Description |
| --- | --- |
| [**Implementation Plan (`docs/IMPLEMENTATION_PLAN.md`)**](docs/IMPLEMENTATION_PLAN.md) | Original AI-native specification-driven implementation plan artifact |
| [**Walkthrough (`docs/WALKTHROUGH.md`)**](docs/WALKTHROUGH.md) | Build, verification, and architecture walkthrough artifact |
| [**Specification (`SPEC.md`)**](SPEC.md) | Functional & technical specification, data model, tenure rules, API contract |
| [**Hosting & Security (`docs/HOSTING_AND_SECURITY.md`)**](docs/HOSTING_AND_SECURITY.md) | TLS/Caddy, Sanctum, Keychain/Keystore, SQLite WAL backups, PostgreSQL scaling path |
| [**Frontend README (`zylu_frontend/README.md`)**](zylu_frontend/README.md) | Flutter previews, APK, architecture, folder structure, Mermaid flows, build & tests |
| [**Backend README (`zylu_backend/README.md`)**](zylu_backend/README.md) | Laravel previews, Render/Docker hosting, architecture, API reference, Postman & tests |

## Structure

```text
zylu/
├── README.md                   # Monorepo overview, previews, APK, Postman & quick start
├── SPEC.md                     # Functional & technical specification
├── render.yaml                 # Render Blueprint IaC (Docker Free, Singapore, /health)
├── assets/
│   ├── releases/               # zylu-universal.apk (armeabi-v7a, arm64-v8a, x86_64)
│   └── screenshots/
│       ├── android/            # 7 Android screenshots (Login -> Settings)
│       ├── ios/                # 7 iOS screenshots (Login -> Settings)
│       └── backend/            # Render deployment & Postman live API screenshots
├── docs/
│   ├── IMPLEMENTATION_PLAN.md  # Initial implementation plan artifact
│   ├── WALKTHROUGH.md          # Engineering walkthrough artifact
│   └── HOSTING_AND_SECURITY.md # TLS, Caddy, Sanctum, SQLite WAL backup guide
├── postman/
│   ├── Zylu_Employee_Management.postman_collection.json   # All 13 backend API requests
│   ├── Zylu_Production.postman_environment.json           # Live Render HTTPS base URL
│   └── Zylu_Local.postman_environment.json                # Local Laravel dev base URL
├── scripts/
│   ├── verify_all.sh           # Automated quality gate (LOC, lint, analyze, coverage)
│   └── check_coverage.py       # Pure-Python LCOV threshold checker
├── zylu_backend/               # Laravel 13 + Sanctum + Larastan max + Pint + Pest (100%)
└── zylu_frontend/              # Flutter 3.50 + GetX + offline-first SQLite + 5 languages
```

## Servers, Hosting, Database & Security Summary

| Layer | Implementation |
| --- | --- |
| **Cloud Server / Hosting** | **Render Web Service** (`zylu-backend`, Docker `Dockerfile.render`, Free plan, Singapore region, Blueprint `render.yaml`, auto-deploy from `main`) · Self-hosted VPS stack also included (`Dockerfile`, `docker-compose.yml`, `Caddyfile` Let's Encrypt TLS 1.3) |
| **Live API & Health** | `https://zylu-backend.onrender.com/api/v1` · Health: `https://zylu-backend.onrender.com/api/v1/health` |
| **Databases** | **Backend:** SQLite 3 (WAL mode, FK ON, busy timeout `5000ms`, PostgreSQL-ready migrations, deterministic `EmployeeSeeder` with 25 live + 1 trashed `ZYL-TR01`) · **Frontend:** Offline-first `sqflite` local DB + outbox queue |
| **Authentication & Security** | Laravel Sanctum bearer tokens stored in `flutter_secure_storage` (Keychain/Keystore), `SecurityHeadersMiddleware` (`HSTS`, `nosniff`, `DENY`), CORS whitelist, rate limits (`5/min` auth, `60/min` API), strict `.trim()` validation, UUIDv4 primary keys, optional TLS pinning (`SSL_PIN_SHA256`) |
| **Cold-Start Resilience** | Render free tier sleeps when idle (~50s wake-up); Flutter uses `75s`/`90s` timeouts, silent startup `/health` warm-up, friendly retry messages, and full offline-first continuity |

## Quick Start

### 1. Backend (`zylu_backend/`)

```bash
cd zylu_backend
# If Homebrew php@8.5 is keg-only:
export PATH="/opt/homebrew/opt/php@8.5/bin:$PATH"

php artisan migrate --seed
php artisan serve --host=0.0.0.0 --port=8000
```

Demo seeded credentials (strictly local/dev — configurable via `.env`):
- **Email:** `admin@zylu.local`
- **Password:** `Password@123`

### 2. Frontend (`zylu_frontend/`)

By default, the app connects to the live HTTPS Render backend (`https://zylu-backend.onrender.com/api/v1`).

```bash
cd zylu_frontend
flutter pub get

# Run against live production API (default):
flutter run

# Local dev override (iOS Simulator / macOS):
flutter run --dart-define=API_BASE_URL=http://127.0.0.1:8000/api/v1

# Local dev override (Android Emulator):
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1
```

### Live Links & Repositories
- **Monorepo:** https://github.com/dharambudh1/zylu
- **Frontend (`zylu_frontend`):** https://github.com/dharambudh1/zylu/tree/main/zylu_frontend
- **Backend (`zylu_backend`):** https://github.com/dharambudh1/zylu/tree/main/zylu_backend
- **Live API Base URL:** `https://zylu-backend.onrender.com/api/v1`
- **Health Check:** https://zylu-backend.onrender.com/api/v1/health

## Postman Collection (All Backend APIs)

Import all 13 backend API requests (covering `Health`, `Auth`, and full `Employees` CRUD/lifecycle) plus ready-to-use environment files:

- **Collection:** [Zylu_Employee_Management.postman_collection.json](postman/Zylu_Employee_Management.postman_collection.json)
- **Production Env (`Render HTTPS`):** [Zylu_Production.postman_environment.json](postman/Zylu_Production.postman_environment.json)
- **Local Env (`127.0.0.1:8000`):** [Zylu_Local.postman_environment.json](postman/Zylu_Local.postman_environment.json)

**Quick Start:**
1. Open Postman → **Import** → drop in the collection JSON and either (or both) environment JSONs.
2. Select **Zylu Production** or **Zylu Local** from the environment dropdown.
3. Run **`Health → Health Check`** (wakes Render free tier if asleep — first request can take ~50s).
4. Run **`Auth → Login (Auto-saves token)`** — automatically stores `{{auth_token}}` for all protected routes.
5. Run any **`Employees`** endpoint — **`Create Employee`** auto-saves `{{employee_id}}` for Get/PUT/PATCH/Soft Delete/Restore/Force Delete.
6. Run **`Auth → Logout`** when done to revoke your token.

> **Transparency Notes:** Never save bearer tokens in a **Public** Postman Workspace. `POST /auth/login` is rate-limited to `5 req/min` (`60 req/min` for other API routes), `PATCH` requires full-resource fields matching `PUT`, and Render's free-tier SQLite DB resets to the seeded 25 live + 1 trashed (`ZYL-TR01`) records on redeploy/restart. Full details in [zylu_backend/README.md](zylu_backend/README.md#postman-collection-all-backend-apis).

## Features & Specifications

| Category | Feature / Specification |
| --- | --- |
| **Core CRUD & Lifecycle** | View, Add, Edit (all fields including **Joining / Resignation / Relieving Dates** & **Work Mode**), Soft Delete, Trash view, Restore, and Permanent Force Delete (`204 No Content`) |
| **5+ Year Highlight & Trophy Tiers** | Exact-date calendar comparison (never stored in DB, leap-year Feb 29 safe). Active employees strictly `> 5y` highlight in **Emerald green** (exact `5y 0m 0d` is **not** highlighted). Tiers: **Veteran** (`>5–8y`), **Pillar** (`>8–12y`), **Legend** (`>12y`, Gold `#D4AF37` trophy) |
| **Search, Filter, Sort & Pagination** | Debounced search (name, code, role, email), quick filter chips (`All`, `5+ Years`, `Active`, `Trash`), multi-facet filter sheet (`status`, `type`, `work_mode`, `department`, `sort_by`, `sort_dir`), server + offline pagination (`Load More`), and delta sync (`updated_since`) |
| **Offline-First & Auto-Sync** | Local SQLite (`sqflite`) source of truth + outbox queue; **automatic single-flight coalesced sync** on login (instant, non-blocking navigation), cold start, app resume (`2s` debounce), reconnect, and `30s` polling; single-batch `upsertAll` merge; empty-DB stale-cursor recovery; explicit **Loading / Error (Retry) / Empty** states; **Auto / Online / Offline / Flaky** network simulator (`Auto` never blocks on flaky `connectivity_plus`) |
| **Smart Retries & Conflicts** | Exponential backoff + jitter, honors `429 Retry-After`, stops non-retryable `422`, merges `409` via LWW + tombstone tie-break, pauses `401` without losing offline mutations |
| **Validation & Parsing** | Strict client + server validation, `.trim()` normalization before validate/send/receive, safe `fromJson`/`toJson` parsers, idempotent UUIDv4 creates |
| **Performance & Caching** | Flutter `compute()` isolate JSON decoding, in-memory `TtlCache` (TTL expiration, hit/miss, invalidation), Laravel version-keyed `EmployeeCacheService` (`employees:v{version}:{sha256}`), subtle `Hero`/`AnimatedContainer`/`TweenAnimationBuilder` motion |
| **Multi-Theme & 5 Indian Languages** | Live persisted **System / Light / Dark** themes + **English (`en_IN`)**, **Hindi (`hi_IN`)**, **Telugu (`te_IN`)**, **Tamil (`ta_IN`)**, **Kannada (`kn_IN`)** |
| **Design & Platform UX** | `ionio.ai`-inspired minimalist ink/gold palette + **Hugeicons**; floating pill CTAs; locked `48px` centered search field; Android `edgeToEdge` (Gesture / 2-button / 3-button nav); iOS explicit back button + `Transition.cupertino`; global tap-outside keyboard dismissal |
| **Hosting, DB & Cold-Start Resilience** | Live **Render** Docker deployment (`Dockerfile.render`, `render.yaml`, auto-deploy from `main`), VPS HTTPS stack (`Dockerfile`, `docker-compose.yml`, `Caddyfile`), SQLite WAL (PostgreSQL-ready migrations), `75s`/`90s` timeouts + silent `/health` warm-up + friendly errors for Render ~50s free-tier cold starts |
| **Security** | Laravel Sanctum bearer tokens stored in `flutter_secure_storage` (Keychain/Keystore), `SecurityHeadersMiddleware` (`HSTS`, `nosniff`, `DENY`), CORS whitelist, rate limiting (`5/min` auth, `60/min` API), UUIDv4 keys, optional TLS pinning (`SSL_PIN_SHA256`) |
| **Testing & Code Quality** | Strict `<= 200 LOC` per authored file, **0 errors / 0 warnings / 0 infos** (`flutter analyze`, Larastan `level: max`, Pint `--test`), **27/27** Flutter tests, **18/18** Pest tests (**168 assertions, `100.0%` line coverage**) |
| **API & Developer Tooling** | Full **Postman Collection v2.1** (all 13 requests) + **Production & Local environments** + live Render & Postman screenshots + initial **Implementation Plan** & **Walkthrough** artifacts |

## Verify Quality Gates

```bash
bash scripts/verify_all.sh --loc-only
bash scripts/verify_all.sh --backend
bash scripts/verify_all.sh --frontend
```
