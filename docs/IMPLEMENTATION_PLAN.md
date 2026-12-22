# Zylu Employee Management — Implementation Plan

## Goal Description

Build a specification-driven, production-structured **Employee Management** full-stack application under `~/Desktop/zylu/` consisting of:

- **`~/Desktop/zylu/zylu_backend/`** — **Laravel 13** (PHP 8.6), **SQLite (WAL mode)**, **Laravel Sanctum** token auth, strict layered REST API (`Thin Controllers → FormRequests → DTOs/Enums → Services → Eloquent Models + API Resources`), **Larastan level `max`**, **Laravel Pint**, and **Pest** with **100% line coverage**.
- **`~/Desktop/zylu/zylu_frontend/`** — **Flutter 3.50 / Dart 3.14**, **GetX** state management + DI + routing, **Clean Architecture** (`core / domain / data / presentation`), **offline-first SQLite** (`sqflite` + `sqflite_common_ffi` for tests/desktop) with smart retries, exponential backoff + jitter, LWW + tombstone conflict resolution (modeled on `~/Desktop/id8devhub_assessment`), **ionio.ai-inspired Light/Dark/System themes**, **Hugeicons**, and **5 Indian languages** (`en_IN`, `hi_IN`, `te_IN`, `ta_IN`, `kn_IN`).
- **`~/Desktop/zylu/SPEC.md`**, **`README.md`**, **`docs/HOSTING_AND_SECURITY.md`**, and deployment configs (`Dockerfile`, `docker-compose.yml`, `Caddyfile`, SQLite backup script).

### Requirement Coverage Matrix (All 15 Points)

| # | Requirement | Planned Solution |
| --- | --- | --- |
| 1 | `~/Desktop/zylu/{zylu_frontend, zylu_backend}` | Fresh folders; `~/Desktop/zylu_employee_management` left untouched |
| 2 | GetX (Flutter) + Best architecture (Laravel) | GetX + Clean Architecture; Laravel stateless API with Thin Controllers, FormRequests, DTOs, Enums, Actions/Services, Resources, Sanctum |
| 3 | Full CRUD + Soft Delete + Pagination | List (paginated), Show, Create, Update, Soft Delete, Trashed list, Restore, Force Delete, Stats KPIs |
| 4 | Enhanced Employee Data Model | UUIDv4 PK, unique code/email, `client_updated_at`, `version`, `deleted_at`, `notes`, strict enums & dynamic calculated fields |
| 5 | SQLite (enhanced) | SQLite WAL mode + foreign keys + busy timeout + composite indexes; migrations remain MySQL/PostgreSQL portable |
| 6 | Search, Sort, Filter, Debounce, Pagination | Server + offline SQLite mirror; 350ms GetX `debounce`; whitelisted sort; multi-facet filters; paginated list + load-more |
| 7 | Green highlight > 5 yrs + tier system + trophy | Dynamic exact-date calculation (`> 5 yrs` & `active` only); 6 tenure tiers (`none`, `rising`, `established`, `veteran`, `pillar`, `legend`) with Emerald/Silver/Gold trophies |
| 8 | Offline-first + smart retries + backoff | Local SQLite source of truth, outbox sync queue, error-aware smart retries (`429 Retry-After`, `422` non-retryable, `409` merge, `401` pause), exponential backoff + jitter, lifecycle resume flush, network simulator |
| 9 | Clean code, `<= 200 LOC` per file | Modular single-responsibility files enforced by automated `scripts/check_loc.sh` across all authored `.php` and `.dart` files |
| 10 | Strict lint: 0 info, 0 warning, 0 errors | Flutter strict `analysis_options.yaml` + `dart format`; Laravel Larastan `max` + Pint (`declare_strict_types: true`) |
| 11 | Multi-theme + 5 Indian languages | System / Light / Dark persisted; English, Hindi, Telugu, Tamil, Kannada via GetX `Translations` + parity test |
| 12 | `ionio.ai` design + `hugeicons` | Ionio palette (`#0F172A` ink, `#D4AF37` gold, `#FAFAFA`/`#09090B` surfaces, capsule pill chrome) + `#059669`/`#34D399` emerald highlight + `hugeicons: ^4.5.0` everywhere |
| 13 | Inspired by `fieldsync-id8devhub-assessment` | Ports `RetryPolicy`, `SyncScheduler`, LWW + tombstone resolver, stale-sync race guard, `BackgroundSyncCoordinator`, `NetworkMode` simulator |
| 14 | 100% test coverage + edge cases | Pest `--coverage --min=100` (backend `app/`) & `flutter test --coverage` + LCOV gate asserting 100.0% on `lib/` |
| 15 | Hosting, Connection, Server, DB, Security | Sanctum auth + `flutter_secure_storage`, TLS 1.3 via Caddy, security headers middleware, CORS whitelist, rate limiting, SQLite WAL backup + PostgreSQL scaling path |

---

## User Review Required

> [!IMPORTANT]
> **System tool installation on execution:** Running the plan will execute `brew install php composer` (installs PHP 8.6.1 and Composer 2.11.4) and install a PHP coverage driver (`pcov` via `pecl install pcov`, falling back to `xdebug` if `pcov` does not yet compile cleanly on PHP 8.6). No global `pip` or system file overrides are needed.

> [!IMPORTANT]
> **Authentication & Reviewer Experience:** Laravel Sanctum protects all `/api/v1/employees*` routes using bearer tokens stored in `flutter_secure_storage`. A database seeder provisions a demo admin account from `.env` defaults (`DEMO_ADMIN_EMAIL` / `DEMO_ADMIN_PASSWORD`, e.g., `admin@zylu.local` / `Password@123` — strictly local/demo only, never production) and shows a subtle reviewer hint on the login screen.

> [!NOTE]
> **Existing folder preserved:** `~/Desktop/zylu_employee_management` will remain untouched. All new work lives inside `~/Desktop/zylu/`.

> [!WARNING]
> **Flutter 3.50 + `get: 4.7.3` lint nuance:** In your FieldSync repo (`analysis_options.yaml`), `deprecated_member_use: ignore` was needed because `get: 4.7.3` references `package:flutter/material.dart` rather than `package:material_ui`. We will verify during execution whether Flutter 3.50 still emits that info; if zero deprecations appear we keep it enabled strictly, otherwise we will scope/document that exact ignore line cleanly rather than weakening any safety rule.

> [!NOTE]
> **Offline-safe typography:** To preserve true offline-first behavior (zero runtime font downloads), `fontFamily` uses platform-native sans/serif/monospace styling tuned to match `ionio.ai`'s `Inter` / `JetBrains Mono` hierarchy, with native OS fallback fonts for Devanagari, Telugu, Tamil, and Kannada scripts.

---

## Architecture & Key Flows

### 1. System Architecture

```mermaid
flowchart LR
    subgraph Mobile["zylu_frontend (Flutter 3.50 + GetX)"]
        UI["Screens & Hugeicons Widgets"]
        CTRL["GetX Controllers (Debounce, Theme, L10n, Sync)"]
        DOM["Domain (Entities, Enums, TenureCalc, LWW Resolver, UseCases)"]
        DATA["Data (SQLite Cache/Outbox, Dio Remote, SecureStorage)"]
        SYNC["SyncEngine (RetryPolicy, SyncScheduler, Connectivity, Lifecycle)"]
    end

    subgraph Edge["Production Edge (Optional Deployment)"]
        CADDY["Caddy TLS 1.3 Reverse Proxy (HTTPS + HSTS)"]
    end

    subgraph Server["zylu_backend (Laravel 13 + PHP 8.6)"]
        MW["SecurityHeaders + CORS + Throttle + Sanctum"]
        API["Thin v1 Controllers + FormRequests + Resources"]
        SVC["Services (EmployeeService, TenureCalculator, SyncService)"]
        DB[("SQLite WAL DB (Portable Eloquent Schema)")]
    end

    UI --> CTRL --> DOM --> DATA
    SYNC --> DATA
    DATA <-->|"HTTPS JSON / Bearer Token"| CADDY <--> MW --> API --> SVC --> DB
```

### 2. Offline-First Write, Smart Retry & Exponential Backoff

```mermaid
flowchart TD
    A["User Creates / Edits / Soft-Deletes / Restores / Force-Deletes"] --> B["Persist locally FIRST in SQLite employees_cache"]
    B --> C["Emit broadcast stream update to GetX UI"]
    C --> D{"SyncScheduler.acquire(employeeId)?"}
    D -- "Already running" --> E["Skip duplicate request"]
    D -- "Acquired" --> F{"Auth token valid & NetworkMode allows?"}
    F -- "No token / 401" --> P["Pause queue (keep mutations intact), set sessionExpired"]
    F -- "Offline / Flaky" --> G["Mark FAILED, increment retryCount"]
    F -- "Online" --> H["Call Laravel API (UUIDv4 idempotent)"]
    H -- "200 / 201 / 204" --> I{"Newer local mutation during flight?"}
    I -- "Yes" --> J["Discard stale response & preserve newer local row"]
    I -- "No" --> K["Mark SYNCED, store server_updated_at & version"]
    H -- "422 Validation" --> L["Mark NEEDS_ATTENTION (no retry loop), surface field errors"]
    H -- "409 Conflict" --> M["Trigger pull-and-merge (LWW + tombstone tie-break)"]
    H -- "408 / 429 / 5xx / Timeout" --> G
    G --> N["Delay = Retry-After OR min(max, base * 2^attempt) + jitter"]
    N --> O{"retryCount < maxAttempts?"}
    O -- "Yes" --> Q["Save next_retry_at, schedule Timer & show 'Retry in Ns'"]
    O -- "No" --> R["Await manual Retry, foreground resume, or connectivity regain"]
```

### 3. Two-Way Conflict Resolution (LWW + Tombstone Tie-Break)

```mermaid
flowchart LR
    L["Local Row"] --> C{"local.needsSync?"}
    R["Remote Row"] --> C
    C -- "No" --> N{"remote.serverUpdatedAt > local.serverUpdatedAt?"}
    N -- "Yes" --> AR["Accept Remote"]
    N -- "No" --> KL["Keep Local"]
    C -- "Yes" --> T{"Compare UTC effective updatedAt"}
    T -- "remote newer" --> AR
    T -- "local newer" --> KL
    T -- "exact tie" --> D{"remote.isDeleted && !local.isDeleted?"}
    D -- "Yes" --> AR
    D -- "No" --> KL
```

---

## Enhanced Employee Data Model & Business Rules

### Database Schema (`employees` table — SQLite WAL, portable to MySQL/Postgres)

| Column | Type | Constraints / Notes |
| --- | --- | --- |
| `id` | `uuid` (`string(36)`) | Primary key; client-generatable UUIDv4 for offline idempotency |
| `employee_code` | `string(32)` | Required, unique (normalized uppercase, e.g. `ZYL-0001`) |
| `photo_url` | `string(2048)` | Nullable; validated `http`/`https` URL |
| `first_name` | `string(80)` | Required, trimmed |
| `last_name` | `string(80)` | Required, trimmed |
| `email` | `string(255)` | Required, unique (normalized lowercase) |
| `phone_number` | `string(24)` | Nullable; validated lenient international format (`+` and digits/spaces/hyphens) |
| `designation` | `string(120)` | Required |
| `department` | `string(100)` | Required, indexed |
| `total_experience_months` | `unsignedInteger` | Required, `>= 0`, `>= relevant_experience_months` |
| `relevant_experience_months` | `unsignedInteger` | Required, `>= 0`, `<= total_experience_months` |
| `joining_date` | `date` | Required, indexed (`YYYY-MM-DD`) |
| `resignation_date` | `date` | Nullable; `>= joining_date` |
| `relieving_date` | `date` | Nullable; `>= resignation_date` (if set) and `>= joining_date` |
| `employment_status` | `string(32)` | Required, backed enum, indexed |
| `employment_type` | `string(32)` | Required, backed enum, indexed |
| `work_location` | `string(120)` | Nullable |
| `work_mode` | `string(16)` | Nullable, backed enum, indexed |
| `notes` | `text` | Nullable enhancement (`max:1000`) |
| `client_updated_at` | `timestamp` (UTC) | Nullable enhancement; client edit timestamp for LWW sync |
| `version` | `unsignedInteger` | Default `1`, incremented on every update (optimistic concurrency) |
| `created_at` | `timestamp` (UTC) | Required |
| `updated_at` | `timestamp` (UTC) | Required, indexed (for delta sync `updated_since`) |
| `deleted_at` | `timestamp` (UTC) | Nullable (`SoftDeletes`), indexed |

**Composite Index:** `(employment_status, joining_date, deleted_at)` for fast green-highlight filtering and KPI counts.

### Backed Enums

- **`EmploymentStatus`**: `active`, `inactive`, `serving_notice_period`, `relieved`, `terminated`, `retired`
  - *Still employed*: `active`, `inactive`, `serving_notice_period`
  - *Employment ended*: `relieved`, `terminated`, `retired`
- **`EmploymentType`**: `full_time`, `part_time`, `contractual`, `intern`, `consultant`, `freelancer`
- **`WorkMode`**: `onsite`, `remote`, `hybrid`
- **`TenureTier`** (calculated, never stored): `none`, `rising`, `established`, `veteran`, `pillar`, `legend`

### Dynamic Calculated Fields (NEVER stored in DB)

Computed on every API response by `TenureCalculator` (backend) and mirrored identically by `EmployeeTenureCalculator` (frontend for offline reads):

| Field | Rule |
| --- | --- |
| `full_name` | `trim("$first_name $last_name")` |
| `effective_end_date` | If status is ended (`relieved`, `terminated`, `retired`) AND `relieving_date` is set → `relieving_date`; otherwise → `asOfDate` (start of day in configured `APP_TIMEZONE`, default `Asia/Kolkata`, injectable for deterministic tests). |
| `experience_in_current_company_months` | Exact completed calendar months from `joining_date` to `effective_end_date` (clamped to `0` if `effective_end_date < joining_date`). |
| `tenure_breakdown` | `{ years, months, days, total_days }` using calendar-date arithmetic. |
| `is_highlighted` | `true` **iff** `employment_status === active` AND `effective_end_date > joining_date.addYearsNoOverflow(5)` (strict date comparison — **never** rounded months). Exactly 5 years (`2021-12-22` on `2026-12-22`) → **`false`**. Leap-year `2020-02-29` → `addYearsNoOverflow(5)` is `2025-02-28`, so `2025-02-28` → **`false`**, `2025-03-01` → **`true`**. |
| `tenure_tier` | See matrix below. |

| Tier | Condition (Active only unless noted) | Highlighted Green? | Trophy Visual |
| --- | --- | :---: | --- |
| `none` | Non-active OR `< 1 year` | No | None |
| `rising` | Active, `>= 1 yr` and `< 3 yrs` | No | None (neutral badge) |
| `established` | Active, `>= 3 yrs` and `<= 5 yrs` *(incl. exact 5 yrs)* | No | None (slate milestone pill) |
| `veteran` | Active, `> 5 yrs` and `<= 8 yrs` | **Yes (Emerald)** | Bronze/Emerald Trophy |
| `pillar` | Active, `> 8 yrs` and `<= 12 yrs` | **Yes (Emerald)** | Silver Trophy |
| `legend` | Active, `> 12 yrs` | **Yes (Emerald)** | Ionio Gold (`#D4AF37`) Trophy |

> **SQL Highlight Filter Equivalence:** On `GET /api/v1/employees?highlighted=true`, filter `employment_status = 'active'` AND `joining_date < cutoffDate` (where `cutoffDate = asOfDate->subYearsNoOverflow(5)->format('Y-m-d')`) — Wait: verify leap year! On `2025-02-28`, `2025-02-28 - 5 years` no-overflow is `2020-02-28`, so `2020-02-29 < 2020-02-28` is `false` (correct!). On `2025-03-01`, `2025-03-01 - 5 years` is `2020-03-01`, so `2020-02-29 < 2020-03-01` is `true` (correct!). Both SQL and PHP agree 100% on every single calendar day including Feb 29. (And we will test that exact edge case on both backend SQL and PHP calculator and frontend Dart calculator!)

### REST API Contract (`/api/v1`)

| Method | Path | Auth | Purpose |
| --- | --- | :---: | --- |
| `GET` | `/api/v1/health` | Public | Health + DB connectivity check |
| `POST` | `/api/v1/auth/login` | Public (throttled `5/min`) | Issue Sanctum token + user profile |
| `POST` | `/api/v1/auth/logout` | Sanctum | Revoke current access token |
| `GET` | `/api/v1/auth/me` | Sanctum | Current authenticated user |
| `GET` | `/api/v1/employees` | Sanctum | Paginated list (`search`, `status`, `type`, `work_mode`, `department`, `highlighted`, `tier`, `trashed`, `sort_by`, `sort_dir`, `per_page`, `page`, `updated_since`) |
| `GET` | `/api/v1/employees/stats` | Sanctum | KPI totals (total, active, highlighted, tiers, trashed, departments list) |
| `GET` | `/api/v1/employees/{id}` | Sanctum | Show single employee (supports `?with_trashed=1`) |
| `POST` | `/api/v1/employees` | Sanctum | Create employee (idempotent on client-supplied UUID `id`; returns `201` on create, `200` if identical UUID already exists) |
| `PUT/PATCH` | `/api/v1/employees/{id}` | Sanctum | Update employee (supports LWW `client_updated_at` check; returns `409` with server record if stale conflict detected) |
| `DELETE` | `/api/v1/employees/{id}` | Sanctum | Soft delete (`200` with deleted record / tombstone) |
| `POST` | `/api/v1/employees/{id}/restore` | Sanctum | Restore soft-deleted employee |
| `DELETE` | `/api/v1/employees/{id}/force` | Sanctum | Permanent delete (`204`) |

---

## Proposed Changes

### Component 1: Workspace Spec, Docs & Quality Gate (`~/Desktop/zylu/`)

#### [NEW] [SPEC.md](../SPEC.md)
Formal specification-driven document defining functional/non-functional requirements, API contract, data model, exact 5-year leap-year tenure/tier rules, offline sync state machine, conflict resolution rules, error-code retry matrix, and test matrix.

#### [NEW] [README.md](../README.md)
Quick-start instructions for backend (`php artisan serve` + migrations + seeders), frontend (`flutter run` with `--dart-define=API_BASE_URL=...`), demo credentials, quality gate commands, screenshots checklist, and architecture summary.

#### [NEW] [HOSTING_AND_SECURITY.md](../docs/HOSTING_AND_SECURITY.md)
Covers local vs production topology, TLS 1.3 / HSTS, Caddy/Nginx reverse proxy, certificate pinning guide in Dio, Sanctum token lifecycle & `flutter_secure_storage`, rate limiting, CORS, SQLite WAL tuning & Litestream/scheduled backup runbook, PostgreSQL migration path, and OWASP API security checklist.

#### [NEW] [verify_all.sh](../scripts/verify_all.sh)
Single gate script that verifies:
- `<= 200 LOC` for every authored file under `zylu_backend/{app,database,routes,tests}` and `zylu_frontend/{lib,test}`
- `pint --test`, `phpstan analyse`, `pest --coverage --min=100`
- `dart format --output=none --set-exit-if-changed lib test`, `flutter analyze`, `flutter test --coverage`, and `check_coverage.py` asserting **100.0%** line coverage on `zylu_frontend/lib/`

#### [NEW] [check_coverage.py](../scripts/check_coverage.py)
Lightweight pure-Python LCOV parser (since `lcov` CLI is not installed) printing per-file missed lines and exiting non-zero if any line in `lib/` is uncovered.

---

### Component 2: Backend (`~/Desktop/zylu/zylu_backend/` — Laravel 13 + PHP 8.6 + SQLite WAL)

Every PHP file strictly `<= 200 LOC` and starts with `declare(strict_types=1);`.

#### Configuration & Quality Setup
- Install PHP 8.6 & Composer via Homebrew; scaffold Laravel 13 into `~/Desktop/zylu/zylu_backend`
- Require `laravel/sanctum`; dev-require `larastan/larastan`, `laravel/pint`, `pestphp/pest`, `pestphp/pest-plugin-laravel`
- Install `pcov` (or fallback `xdebug`) for coverage measurement
- Configure:
  - `phpstan.neon` (`level: max`, `app/`, `database/`, `routes/`, `tests/`)
  - `pint.json` (`preset: laravel`, `declare_strict_types: true`, `ordered_imports: alpha`)
  - `phpunit.xml` (`<source><include>app</include></source>`, in-memory SQLite for tests)
  - `config/database.php` (enable SQLite WAL, `foreign_keys`, `busy_timeout = 5000`)
  - `config/cors.php` (explicit env-driven `CORS_ALLOWED_ORIGINS`)
  - `config/zylu.php` (timezone, `max_per_page`, `demo_admin` config, `rate_limit`)

#### Database Layer (`database/`)
- `migrations/*_create_employees_table.php` — full enhanced schema + indexes + composite index
- `factories/EmployeeFactory.php` — rich states: `active()`, `highlightedVeteran()`, `pillar()`, `legend()`, `exactFiveYears()`, `leapDayJoiner()`, `relieved()`, `inactive()`, `servingNotice()`, `trashed()`
- `seeders/DatabaseSeeder.php` & `seeders/EmployeeSeeder.php` — idempotent seeding of demo admin user + 28 diverse employees spanning all statuses, types, work modes, departments, Indian cities, exact-5-yr edge case, leap-year joiner, veteran/pillar/legend trophy tiers, and 2 soft-deleted records.

#### Domain & Application Layer (`app/`)
- `Enums/`: `EmploymentStatus.php`, `EmploymentType.php`, `WorkMode.php`, `TenureTier.php`
- `DTOs/`: `TenureResult.php`, `EmployeeFilterParams.php` (readonly value objects)
- `Models/`: `User.php` (Sanctum `HasApiTokens`), `Employee.php` (UUID PK, `SoftDeletes`, strict casts, fillable, zero stored calculated columns)
- `Services/`:
  - `TenureCalculator.php` — pure, clock-injectable exact-date tenure, leap-year-safe 5-year threshold, and 6-tier calculator
  - `EmployeeQueryBuilder.php` — search, multi-facet filters, SQL-accurate `highlighted` & `tier` filters, whitelisted sorting, delta `updated_since`, `trashed` mode
  - `EmployeeService.php` — idempotent create (UUID check), LWW-aware update with `version` bump & `409` stale conflict detection, soft delete, restore, force delete
  - `EmployeeStatsService.php` — KPI aggregation + distinct departments
- `Http/Middleware/`:
  - `SecurityHeadersMiddleware.php` (`X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`, `Strict-Transport-Security`, `Permissions-Policy`)
- `Http/Requests/`:
  - `LoginRequest.php`, `ListEmployeesRequest.php`, `StoreEmployeeRequest.php`, `UpdateEmployeeRequest.php`
- `Http/Resources/`:
  - `EmployeeResource.php` (includes dynamic `full_name`, `experience_in_current_company_months`, `tenure_breakdown`, `is_highlighted`, `tenure_tier`, UTC ISO-8601 timestamps)
  - `UserResource.php`
- `Http/Controllers/Api/V1/`:
  - `HealthController.php`, `AuthController.php`, `EmployeeController.php`, `EmployeeLifecycleController.php` (restore / force-delete / stats, keeping every controller well under 200 LOC)
- `Providers/AppServiceProvider.php` — rate limiters (`api`, `auth`), SQLite WAL pragma listener
- `routes/api.php` — versioned `/api/v1/*` routes

#### Hosting & Deployment Files (`zylu_backend/`)
- `Dockerfile` (multi-stage PHP 8.6-fpm-alpine + SQLite + pdo_sqlite + opcache)
- `docker-compose.yml` (app + Caddy HTTPS reverse proxy + persistent SQLite volume)
- `Caddyfile` (automatic HTTPS / TLS 1.3 + gzip/zstd)
- `scripts/backup_sqlite.sh` (atomic `sqlite3 .backup` with retention rotation)
- `.env.example` (documented security, CORS, Sanctum, demo seed vars)

#### Backend Test Suite (`tests/` — Pest, 100% line coverage on `app/`)
- `Unit/TenureCalculatorTest.php` — every boundary: 0d, future joining date, 364d, 365d, 3y, 5y-1d, exact 5y (`false`), 5y+1d (`true`), leap-year `2020-02-29` (`2025-02-28` vs `2025-03-01`), 8y boundary, 12y boundary, all 6 statuses, relieving date override vs null, `effective_end_date < joining_date`.
- `Unit/EnumsTest.php` — helper methods & values for all backed enums.
- `Feature/AuthTest.php` — login success, invalid credentials, validation, rate limit `429`, `/me`, logout token revocation, unauthenticated `401`.
- `Feature/EmployeeCrudTest.php` — create, idempotent duplicate UUID (`200`), show (live & trashed & `404`), update + version bump, stale `client_updated_at` `409` conflict, soft delete, restore, force delete, `404` on already-deleted/missing, `updated_since` delta sync.
- `Feature/EmployeeValidationTest.php` — every rule: required fields, email/code uniqueness (incl. case normalization), `relevant > total`, `resignation < joining`, `relieving < resignation`, `relieving < joining`, bad enum, bad URL, phone format, max lengths, invalid `sort_by`, `per_page` bounds.
- `Feature/EmployeeFilterAndPaginationTest.php` — search across fields, status/type/work_mode/department multi-filters, `highlighted=true/false` (incl. exact-5-yr & leap-year rows!), all `tier` filters, `trashed=only/with/none`, sort asc/desc, pagination metadata.
- `Feature/EmployeeStatsTest.php` — KPI counts, department list, zero-row empty DB.
- `Feature/HealthAndSecurityTest.php` — health check, security headers present, CORS preflight, throttle `429` with `Retry-After`.

---

### Component 3: Frontend (`~/Desktop/zylu/zylu_frontend/` — Flutter 3.50 + GetX + Offline-First)

Clean Architecture with every Dart file strictly `<= 200 LOC`.

#### Dependencies (`pubspec.yaml`)
- Runtime: `get: ^4.7.3`, `dio: ^5.9.2`, `sqflite: ^2.4.1`, `sqflite_common_ffi: ^2.4.7`, `path: ^1.9.1`, `path_provider: ^2.1.7`, `flutter_secure_storage: ^11.2.0`, `shared_preferences: ^2.5.6`, `connectivity_plus: ^7.3.2`, `hugeicons: ^4.5.0`, `intl: ^0.20.3`, `uuid: ^4.7.0`, `alert_info: ^0.0.8`
- Dev: `flutter_test`, `flutter_lints: ^6.0.0`, `mocktail: ^1.0.4` (only if needed; we can also keep clean hand-written fakes for zero extra magic!)

#### Layer Structure (`lib/`)

```text
lib/
├── main.dart
├── core/
│   ├── config/          # app_config.dart (API_BASE_URL, timeouts, pinning hook)
│   ├── constants/       # app_constants.dart, api_endpoints.dart, storage_keys.dart
│   ├── l10n/            # tr_keys.dart, app_translations.dart, and per-language split maps:
│   │                    # en_in/, hi_in/, te_in/, ta_in/, kn_in/ (<= 200 LOC each)
│   ├── network/         # api_client.dart (Dio + auth interceptor + pinning hook),
│   │                    # api_error.dart (typed retryable vs non-retryable classifier),
│   │                    # connectivity_service.dart, network_mode.dart, retry_policy.dart
│   ├── security/        # secure_token_store.dart (flutter_secure_storage wrapper)
│   ├── sync/            # background_sync_coordinator.dart (AppLifecycleState.resumed)
│   ├── theme/           # app_colors.dart (ionio.ai + emerald), app_text_styles.dart, app_theme.dart
│   └── utils/           # date_formatter.dart, validators.dart, debouncer_helper.dart
├── domain/              # Pure Dart (zero Flutter/Dio/Sqflite imports)
│   ├── entities/        # employee.dart, employee_enums.dart, employee_filter.dart,
│   │                    # employee_stats.dart, paginated_result.dart, auth_user.dart, tenure_info.dart
│   ├── repositories/    # auth_repository.dart, employee_repository.dart
│   ├── services/        # employee_tenure_calculator.dart, employee_conflict_resolver.dart
│   └── usecases/        # auth_usecases.dart, employee_query_usecases.dart,
│                        # employee_mutation_usecases.dart, employee_sync_usecases.dart
├── data/
│   ├── datasources/     # local_database.dart (SQLite schema + WAL),
│   │                    # local_employee_dao.dart (CRUD, search/filter/sort/pagination mirror),
│   │                    # local_session_store.dart (cached profile + sync_meta),
│   │                    # remote_auth_datasource.dart, remote_employee_datasource.dart
│   ├── models/          # employee_model.dart, employee_model_mapper.dart, auth_user_model.dart,
│   │                    # paginated_response_model.dart, employee_stats_model.dart
│   └── repositories/    # auth_repository_impl.dart, employee_repository_impl.dart,
│                        # employee_stream_hub.dart, employee_sync_scheduler.dart,
│                        # employee_sync_state_helper.dart, employee_merge_service.dart,
│                        # employee_sync_executor.dart (smart retry + 401/409/422/429 handling)
└── presentation/
    ├── bindings/        # initial_binding.dart, login_binding.dart,
    │                    # directory_binding.dart, employee_form_binding.dart
    ├── controllers/     # auth_controller.dart, theme_controller.dart, locale_controller.dart,
    │                    # sync_controller.dart, directory_controller.dart,
    │                    # directory_filter_helper.dart, employee_detail_controller.dart,
    │                    # employee_form_controller.dart, employee_form_validator.dart
    ├── routes/          # app_routes.dart, app_pages.dart
    ├── screens/         # login_screen.dart, directory_screen.dart,
    │                    # employee_detail_screen.dart, employee_form_screen.dart,
    │                    # settings_screen.dart
    └── widgets/         # Modular UI components (<= 200 LOC each, 100% Hugeicons):
                         # ionio_capsule_bar.dart, employee_card.dart, employee_avatar.dart,
                         # tenure_trophy_badge.dart, sync_status_badge.dart, kpi_strip.dart,
                         # network_simulator_bar.dart, search_filter_bar.dart,
                         # filter_bottom_sheet.dart, sort_bottom_sheet.dart,
                         # pagination_footer.dart, trash_banner.dart, empty_state.dart,
                         # form_section_card.dart, form_date_field.dart, form_enum_chips.dart,
                         # detail_info_grid.dart, detail_tenure_card.dart,
                         # theme_selector_card.dart, language_selector_card.dart,
                         # app_alerts.dart, confirm_dialog.dart
```

#### Key UI / UX Details (`ionio.ai` Aesthetic + `hugeicons`)
- **Ionio palette:** Crisp white/off-white (`#FAFAFA` / `#FFFFFF`) in Light mode, obsidian (`#09090B` / `#111113`) in Dark mode, Ink `#0F172A`, Ionio Gold `#D4AF37` / `#C9A04C` accents (Legend trophy, capsule border glow, active highlights).
- **Green highlight (`is_highlighted == true`):** Emerald `#059669` (light) / `#34D399` (dark) with soft tinted card background (`#ECFDF5` / `#06281C`), left accent bar, and prominent **Tenure Trophy Badge** (`Veteran`, `Pillar`, `Legend`).
- **Floating capsule navigation & pills:** Glass-inspired capsule header/controls (`borderRadius: 100`, subtle hairline borders), smooth spacing, clean card hierarchy.
- **Directory screen:** KPI strip (Total / Active / 5+ Yrs / Pending Sync), live `LinearProgressIndicator` during sync, offline / `Retry in Ns` banner, `Auto / Online / Offline / Flaky` Network Simulator bar, 350ms debounced search bar, quick chips (`All`, `5+ Years`, `Active`, `Trash`) + Filter/Sort sheets, paginated employee cards with avatar fallback, trophy badge, sync badge & contextual `Retry` button.
- **Employee Detail screen:** Full field view, rich Tenure Progress / Trophy Card (showing exact `Y yrs M mos D days` & countdown to next tier / 5-year milestone!), copyable employee code & UUID, Edit / Soft Delete / Restore / Force Delete actions.
- **Add / Edit Form screen:** Grouped sections (Identity, Role & Experience, Dates & Status, Work & Notes), inline validation (live + server `422` field error mapping!), date pickers with cross-field rules, unsaved-changes `PopScope` guard.
- **Settings screen:** Theme switcher (`System` / `Light` / `Dark`), Language switcher (`English`, `हिन्दी`, `తెలుగు`, `தமிழ்`, `ಕನ್ನಡ`), Sync Queue status + Force Sync Now, API endpoint indicator, Logout (with pending unsynced count warning!).

#### Frontend Test Suite (`test/` — 100% line coverage on `lib/`)
- `core/`: `retry_policy_test.dart`, `api_error_test.dart`, `api_client_test.dart`, `connectivity_service_test.dart`, `background_sync_coordinator_test.dart`, `validators_test.dart`, `date_formatter_test.dart`, `translations_parity_test.dart` (verifies all 5 Indian languages cover 100% of `TrKeys` with non-empty values!)
- `domain/`: `employee_tenure_calculator_test.dart` (full leap-year & exact 5-yr matrix matching backend!), `employee_conflict_resolver_test.dart` (LWW, tie-break tombstone, local-wins, remote-wins)
- `data/`: `employee_model_test.dart`, `local_employee_dao_test.dart` (`sqflite_common_ffi` in-memory full SQLite CRUD/search/filter/sort/pagination/trash!), `remote_auth_datasource_test.dart`, `remote_employee_datasource_test.dart`, `employee_repository_sync_test.dart` (create/edit/delete/restore/force-delete offline, backoff, `429 Retry-After`, `422` non-retryable, `409` conflict merge, `401` pause without data loss, concurrent lock dedup, stale-sync race guard, flaky mode)
- `presentation/`: controller tests (`auth`, `theme`, `locale`, `sync`, `directory` incl. debounce & pagination, `employee_detail`, `employee_form`) + widget tests (`login_screen`, `employee_card` green highlight & all trophy tiers, `directory_screen`, `employee_detail_screen`, `employee_form_screen`, `settings_screen`).

---

## Verification Plan

### Automated Tests & Quality Gates

1. **Tooling install & project verification:**
   ```bash
   brew install php composer
   php -v && composer -V
   ```
2. **File size gate (`<= 200 LOC` everywhere):**
   ```bash
   bash ~/Desktop/zylu/scripts/verify_all.sh --loc-only
   ```
3. **Backend strict lint, static analysis & 100% coverage:**
   ```bash
   cd ~/Desktop/zylu/zylu_backend
   ./vendor/bin/pint --test
   ./vendor/bin/phpstan analyse --memory-limit=2G
   ./vendor/bin/pest --coverage --min=100
   ```
4. **Frontend format, strict analyze & 100% coverage:**
   ```bash
   cd ~/Desktop/zylu/zylu_frontend
   dart format --output=none --set-exit-if-changed lib test
   flutter analyze
   flutter test --coverage
   python3 ~/Desktop/zylu/scripts/check_coverage.py coverage/lcov.info
   ```
5. **End-to-end live API smoke test:**
   ```bash
   cd ~/Desktop/zylu/zylu_backend
   php artisan migrate:fresh --seed
   # Boot ephemeral server, test /health, /auth/login, CRUD, soft delete, restore,
   # force delete, highlighted=true exact-5-year boundary, and clean up server.
   ```

### Manual Verification Checklist (for User / Evaluator)
- Run backend (`php artisan serve --host=0.0.0.0 --port=8000`) and Flutter app (`flutter run --dart-define=API_BASE_URL=http://10.0.2.2:8000/api/v1` on Android emulator or `http://127.0.0.1:8000/api/v1` on iOS simulator).
- Log in with seeded demo credentials; confirm token persists across restart.
- Verify **Active + `> 5 yrs`** employees are highlighted in **green** with **Veteran (Emerald/Bronze) / Pillar (Silver) / Legend (Gold)** trophy badges.
- Verify **exactly 5 years** and **leap-year boundary** employees are **NOT** highlighted green.
- Test **Search (debounced)**, **Sort**, **Filter** (status, type, work mode, department, 5+ yrs, tier), and **Pagination**.
- Test **Create → Edit → Soft Delete → View Trash → Restore → Force Delete**.
- Toggle **Network Simulator** to `Offline` → create/edit/delete → observe immediate UI update + `Pending` badge → switch to `Flaky` → observe `Failed` + `Retry in Ns` exponential backoff countdown → switch to `Online` → observe automatic sync to `Synced` and verify rows in SQLite backend.
- Switch **Theme** (`System` → `Light` → `Dark`) and **Language** (`English`, `हिन्दी`, `తెలుగు`, `தமிழ்`, `ಕನ್ನಡ`), restart app, and verify persistence & clean script rendering.
