# Zylu Backend — Employee Management REST API (Laravel 13)

A strict, production-ready **REST API for offline-first Employee Management** built with **Laravel 13 (PHP 8.5)**, **SQLite (WAL mode)**, **Laravel Sanctum**, **dynamic exact-date tenure calculation** (never persisted in DB), **version-keyed TTL caching**, and **100% Pest line coverage**.

> **Live API:** `https://zylu-backend.onrender.com/api/v1` · **Health:** https://zylu-backend.onrender.com/api/v1/health  
> **Monorepo:** https://github.com/dharambudh1/zylu · **Frontend:** https://github.com/dharambudh1/zylu/tree/main/zylu_frontend · **Backend:** https://github.com/dharambudh1/zylu/tree/main/zylu_backend  
> **Docs & Artifacts:** [Implementation Plan](../docs/IMPLEMENTATION_PLAN.md) · [Walkthrough](../docs/WALKTHROUGH.md) · [Spec](../SPEC.md) · [Hosting & Security](../docs/HOSTING_AND_SECURITY.md) · [Postman Collection](../postman/Zylu_Employee_Management.postman_collection.json) · [Frontend README](../zylu_frontend/README.md)

## Live Deployment & Postman Screenshots

| Render Live Deployment (`zylu-backend`) | Postman Collection & Live API (`200 OK`) |
| :---: | :---: |
| <img src="../assets/screenshots/backend/render_deployment.png" width="420" alt="Render Deployment Dashboard" /> | <img src="../assets/screenshots/backend/postman_collection.png" width="420" alt="Postman Collection Live Response" /> |

---

## 1. Version Information & Required Tooling

| Component | Version |
| --- | --- |
| **API Package Version** | `1.0.0` (`zylu/employee-management-backend`) |
| **PHP** | **`^8.3`** (verified & deployed on **`8.5.14`**; Homebrew keg-only `/opt/homebrew/opt/php@8.5/bin` on macOS) |
| **Laravel Framework** | **`^13.17`** |
| **Auth** | `laravel/sanctum: ^4.0` (bearer tokens) |
| **Database** | SQLite 3 (WAL mode, foreign keys ON, busy timeout `5000ms`) — PostgreSQL-ready migrations |
| **Static Analysis** | `larastan/larastan: ^3.16` (**`level: max`**, 0 errors) |
| **Code Style** | `laravel/pint: ^1.27` (`declare(strict_types=1);` enforced) |
| **Testing & Coverage** | `pestphp/pest: ^4.7` + `pcov` (**18/18 tests, 168 assertions, `100.0%` line coverage**) |
| **Hosting / Containers** | Docker (`Dockerfile.render` for Render/Railway, `Dockerfile` + `docker-compose.yml` + `Caddyfile` for VPS TLS) |

---

## 2. How to Run

### Local Development

```bash
cd zylu_backend

# macOS (if php@8.5 is keg-only):
export PATH="/opt/homebrew/opt/php@8.5/bin:$PATH"

cp .env.example .env
composer install
php artisan key:generate
touch database/database.sqlite
php artisan migrate --seed
php artisan serve --host=0.0.0.0 --port=8000
```

Local API base URL: `http://127.0.0.1:8000/api/v1`

### Demo Seeded Credentials

Configured via `.env` (`DEMO_ADMIN_EMAIL` / `DEMO_ADMIN_PASSWORD`) — never hardcoded in controllers:

| Field | Default Value |
| --- | --- |
| **Email** | `admin@zylu.local` |
| **Password** | `Password@123` |

`EmployeeSeeder` seeds **25 live + 1 soft-deleted (`ZYL-TR01`)** deterministic records with **zero Faker dependency**, including edge cases:
- **`ZYL-0005`** — exact 5-year anniversary (`is_highlighted: false`, `tenure_tier: established`)
- **`ZYL-0011`** — leap-year joiner `2020-02-29` (`is_highlighted: true`, `tenure_tier: veteran`)

### Cloud Deployment

- **Render.com / Railway (Single Container):** Uses [`Dockerfile.render`](Dockerfile.render), [`scripts/start_cloud.sh`](scripts/start_cloud.sh), and root [`../render.yaml`](../render.yaml). Automatically creates SQLite DB, normalizes `APP_KEY` to `base64:`, runs `migrate --force --seed`, caches config/routes, and serves HTTP on `0.0.0.0:$PORT` with health check `/api/v1/health`.
- **Self-Hosted VPS (HTTPS):** Uses [`Dockerfile`](Dockerfile), [`docker-compose.yml`](docker-compose.yml), and [`Caddyfile`](Caddyfile) (automatic Let's Encrypt TLS 1.3 + HSTS). Backups via [`scripts/backup_sqlite.sh`](scripts/backup_sqlite.sh).

### Verify Code Quality & 100% Coverage

```bash
export PATH="/opt/homebrew/opt/php@8.5/bin:$PATH"
./vendor/bin/pint --test                    # 0 style issues
./vendor/bin/phpstan analyse --no-progress  # level: max, 0 errors
./vendor/bin/pest --coverage --min=100      # 18/18 passed, 100.0% line coverage
bash ../scripts/verify_all.sh --loc-only    # Every authored file <= 200 LOC
```

---

## 3. How It Works — Flow Diagrams

### 1. API Request, Auth, Validation & Cache Lifecycle

```mermaid
flowchart TD
    R["Client HTTP Request (/api/v1/...)"] --> H["SecurityHeadersMiddleware + CORS"]
    H --> RL{"Rate Limit OK? (60/min API · 5/min Auth)"}
    RL -- "No" --> E429["429 Too Many Requests + Retry-After"]
    RL -- "Yes" --> A{"Sanctum Bearer Token valid?"}
    A -- "No (protected route)" --> E401["401 Unauthorized"]
    A -- "Yes" --> V["FormRequest: NormalizesEmployeeInput (.trim()) + strict rules"]
    V -- "Invalid" --> E422["422 Unprocessable Entity + field errors"]
    V -- "Valid" --> OP{"Read or Mutation?"}
    OP -- "Read (index / stats)" --> C{"EmployeeCacheService hit?"}
    C -- "Yes" --> RES["EmployeeResource (compute dynamic tenure & tier)"]
    C -- "No" --> DB["SQLite Query (WAL) -> store with versioned TTL"]
    DB --> RES
    OP -- "Write (store / update / delete / restore / force)" --> TX["Persist + LWW check (409 on conflict)"]
    TX --> INV["Bump cache version key (instant invalidation)"]
    INV --> RES
```

### 2. Dynamic Exact-Date Tenure & `>5 Year` Highlight Calculation

```mermaid
flowchart TD
    M["Employee Model (no calculated DB columns)"] --> S{"employment_status == active?"}
    M --> END["end_date = relieving_date ?? today (Asia/Kolkata)"]
    END --> DIFF["Exact calendar diff (years, months, days) · leap-year safe"]
    DIFF --> S
    S -- "No" --> F["is_highlighted = false"]
    S -- "Yes" --> CMP{"joining_date < today.subYearsNoOverflow(5)?"}
    CMP -- "No (exact 5y or less)" --> F
    CMP -- "Yes (strictly > 5y)" --> T["is_highlighted = true"]
    T --> TIER{"Tier by years/months/days"}
    TIER -- ">5y to 8y" --> V["veteran"]
    TIER -- ">8y to 12y" --> P["pillar"]
    TIER -- ">12y" --> L["legend"]
```

### 3. Version-Keyed TTL Caching Strategy

```mermaid
flowchart LR
    K["Key: employees:v{version}:{sha256(params)}"] --> GET{"Cache Hit?"}
    GET -- "Yes" --> RET["Return cached payload"]
    GET -- "No (miss / TTL expired)" --> Q["Run Eloquent query & compute resource"]
    Q --> PUT["Cache::put(key, data, ttl)"]
    PUT --> RET
    W["Any mutation (store/update/destroy/restore/force)"] --> BUMP["Increment version counter"]
    BUMP --> NEXT["All stale keys naturally bypassed on next read"]
```

---

## 4. REST API Endpoints (`/api/v1`)

| Method | Endpoint | Auth | Purpose |
| --- | --- | :---: | --- |
| `GET` | `/health` | Public | Health check (`ok`, timestamp, DB check) |
| `POST` | `/auth/login` | Public (`5/min`) | Issue Sanctum bearer token |
| `GET` | `/auth/me` | Sanctum | Authenticated user profile |
| `POST` | `/auth/logout` | Sanctum | Revoke current access token |
| `GET` | `/employees/stats` | Sanctum | KPI totals, active, highlighted, trashed, tiers, departments |
| `GET` | `/employees` | Sanctum | Paginated list + `search`, `status`, `type`, `work_mode`, `department`, `highlighted`, `tier`, `trashed`, `sort_by`, `sort_dir`, `updated_since` |
| `POST` | `/employees` | Sanctum | Create employee (idempotent UUIDv4 retry supported) |
| `GET` | `/employees/{id}` | Sanctum | Fetch single employee (supports soft-deleted lookup) |
| `PUT/PATCH` | `/employees/{id}` | Sanctum | Update employee (strict validation & `.trim()`) |
| `DELETE` | `/employees/{id}` | Sanctum | Soft delete (`deleted_at` tombstone) |
| `POST` | `/employees/{id}/restore` | Sanctum | Restore soft-deleted employee |
| `DELETE` | `/employees/{id}/force` | Sanctum | Permanently delete employee |

### Postman Collection (All Backend APIs)

Import the pre-built **Postman Collection v2.1** and environment files from [`../postman/`](../postman/):

| File | Purpose |
| --- | --- |
| [`Zylu_Employee_Management.postman_collection.json`](../postman/Zylu_Employee_Management.postman_collection.json) | All **13 requests** across `Health` (1), `Auth` (3), and `Employees` (9 — including separate `PUT` and `PATCH` requests) |
| [`Zylu_Production.postman_environment.json`](../postman/Zylu_Production.postman_environment.json) | `base_url` = `https://zylu-backend.onrender.com/api/v1` |
| [`Zylu_Local.postman_environment.json`](../postman/Zylu_Local.postman_environment.json) | `base_url` = `http://127.0.0.1:8000/api/v1` |

#### Step-by-Step Quick Start
1. Open **Postman** (Desktop or Web) → click **Import**.
2. Drag in `Zylu_Employee_Management.postman_collection.json` and one or both environment files (`Zylu_Production` / `Zylu_Local`).
3. Select the active environment in the top-right dropdown (**Zylu Production** or **Zylu Local**).
4. Open **`Health → Health Check`** and click **Send** to verify the server is awake (returns `200 OK`).
5. Open **`Auth → Login (Auto-saves token)`** and click **Send**. The post-response script automatically saves `token` into `{{auth_token}}`, which all protected requests send as `Authorization: Bearer {{auth_token}}`.
6. Run any endpoint under **`Auth`** or **`Employees`**:
   - **`Create Employee`** automatically saves the created record's UUID into `{{employee_id}}`.
   - **`Get by ID`**, **`PUT`**, **`PATCH`**, **`Soft Delete`**, **`Restore`**, and **`Force Delete`** all reuse `{{employee_id}}` automatically.
7. When finished, run **`Auth → Logout (Revoke Token)`** to revoke the Sanctum token server-side.

#### Important Notes (Transparency)
- **Public Workspaces:** Do **not** save bearer tokens or production credentials into a **Public** Postman Workspace (keep them in a Personal/Private workspace or local environment values only).
- **Rate Limits:** `/api/v1/auth/login` is strictly limited to **`5 req/min`** (`throttle:auth`); all other protected API routes allow **`60 req/min`** (`throttle:api`). Exceeding either returns `429 Too Many Requests` with `Retry-After`.
- **Render Free Tier Cold Start:** The live Render instance spins down after inactivity; the first request may take **`50+ seconds`** to wake up. Hit `Health → Health Check` first if needed.
- **Full-Resource `PATCH`:** Both `PUT` and `PATCH /api/v1/employees/{id}` enforce full-resource validation via `UpdateEmployeeRequest` (by design; the Flutter client sends `PUT`).
- **Response Shapes:** `POST /auth/login` returns a top-level `token` (not `data.token`); `GET /auth/me` returns a top-level `user` (not `data`); `DELETE /employees/{id}/force` returns `204 No Content`.
- **Ephemeral Free-Tier DB:** On Render's free plan, the SQLite file resets to the deterministic `EmployeeSeeder` dataset (25 live + 1 soft-deleted `ZYL-TR01`) on redeploy or restart.

---

## 5. Architecture & Folder Structure

Every authored PHP file under `app/`, `database/`, `routes/`, and `tests/` enforces `declare(strict_types=1);` and is **`<= 200 LOC`**.

```text
zylu_backend/
├── app/
│   ├── DTOs/             # EmployeeFilterParams, TenureResult
│   ├── Enums/            # EmploymentStatus, EmploymentType, TenureTier, WorkMode
│   ├── Http/
│   │   ├── Controllers/Api/V1/  # Auth, Employee, EmployeeLifecycle, Health
│   │   ├── Middleware/          # SecurityHeadersMiddleware
│   │   ├── Requests/            # Login, List, Store, Update + NormalizesEmployeeInput
│   │   └── Resources/           # EmployeeResource (dynamic tenure), UserResource
│   ├── Models/           # Employee (UUIDv4, SoftDeletes), User (Sanctum)
│   ├── Providers/        # AppServiceProvider (rate limiters, SQLite WAL pragmas)
│   └── Services/         # TenureCalculator, EmployeeCacheService, EmployeeQueryBuilder,
│                         # EmployeeService, EmployeeStatsService
├── config/               # cors.php, sanctum.php, zylu.php
├── database/
│   ├── factories/        # EmployeeFactory, UserFactory (dev/test only)
│   ├── migrations/       # DB-agnostic schema (SQLite / PostgreSQL ready)
│   └── seeders/          # DatabaseSeeder, EmployeeSeeder (Faker-free production seed)
├── routes/api.php        # Versioned /api/v1 routes
├── scripts/
│   ├── start_cloud.sh    # Render/Railway entrypoint (DB init, APP_KEY, migrate, seed)
│   └── backup_sqlite.sh  # Atomic live SQLite .backup script (14-day retention)
├── Dockerfile            # PHP 8.5 FPM (for docker-compose + Caddy)
├── Dockerfile.render     # PHP 8.5 single-container HTTP server ($PORT)
├── docker-compose.yml    # App + Caddy TLS reverse proxy stack
└── Caddyfile             # Automatic HTTPS (Let's Encrypt) + HSTS
```

---

## 6. Data Model & Calculated Fields

### Stored Columns (`employees`)
- **Identity:** `id` (UUIDv4 PK), `employee_code` (unique string), `photo_url` (optional URL)
- **Profile:** `first_name`, `last_name`, `email` (unique), `phone_number` (optional), `designation`, `department`
- **Experience & Dates:** `total_experience_months`, `relevant_experience_months`, `joining_date`, `resignation_date` (optional), `relieving_date` (optional)
- **Employment:** `employment_status` (enum), `employment_type` (enum), `work_location` (optional), `work_mode` (enum, optional), `notes` (optional)
- **Sync & Timestamps:** `client_updated_at`, `created_at`, `updated_at`, `deleted_at` (soft delete)

### Dynamically Calculated Fields (Never Stored in DB)
- **`experience_in_current_company_months`** — exact month span (`relieving_date ?? today` minus `joining_date`)
- **`tenure_years`, `tenure_months`, `tenure_days`** — exact calendar breakdown (leap-year safe)
- **`is_highlighted`** — `true` iff `employment_status == active` **AND** exact tenure is strictly `> 5 years` (`5y 0m 0d` is `false`)
- **`tenure_tier`** — `none`, `rising`, `established`, `veteran` (`>5–8y`), `pillar` (`>8–12y`), `legend` (`>12y`)

### Complete Feature & Specification Summary
- **CRUD & Soft-Delete Lifecycle:** Full create (idempotent UUIDv4), read (including trashed lookup), full-resource `PUT`/`PATCH` update, soft delete, trash restore, and permanent force delete (`204 No Content`).
- **Querying & Sync Engine:** Multi-facet filtering (`search`, `status`, `type`, `work_mode`, `department`, `highlighted`, `tier`, `trashed`), safe column sorting, pagination, KPI aggregation (`/employees/stats`), and `updated_since` delta sync.
- **Validation & Normalization:** `NormalizesEmployeeInput` applies `.trim()` to every string before validation; strict date & enum rules return structured `422` errors.
- **Version-Keyed TTL Caching:** `EmployeeCacheService` caches list & stats queries under `employees:v{version}:{sha256}` and bumps the version counter on every mutation for instant invalidation.
- **Deterministic Production Seeding:** Faker-free `EmployeeSeeder` populates 25 live + 1 soft-deleted (`ZYL-TR01`) employees including exact-5-year (`ZYL-0005`) and leap-year Feb 29 (`ZYL-0011`) edge cases.
- **Developer & Deployment Ready:** Render Blueprint (`Dockerfile.render`, `start_cloud.sh`), self-hosted VPS HTTPS stack (`Dockerfile`, `docker-compose.yml`, `Caddyfile`), live SQLite backup script (`backup_sqlite.sh`), and full **Postman Collection v2.1** (13 requests + 2 environments).

---

## 7. Security & Reliability Specifications

- **Sanctum Bearer Auth** with configurable expiration (`SANCTUM_EXPIRATION`).
- **Security Headers Middleware:** `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: strict-origin-when-cross-origin`, `Permissions-Policy`, `Strict-Transport-Security` (HTTPS).
- **CORS Whitelist:** Driven by `CORS_ALLOWED_ORIGINS`; exposes `Retry-After`.
- **Rate Limiting:** `60 req/min` on API routes, `5 req/min` on `/auth/login`.
- **Input Hygiene:** `NormalizesEmployeeInput` trims every string field before validation; `$fillable` allowlists protect against mass assignment; UUIDv4 keys prevent sequential ID enumeration.
- **SQLite Reliability:** `PRAGMA journal_mode=WAL;`, `PRAGMA foreign_keys=ON;`, `PRAGMA busy_timeout=5000;`.
- **Secrets Hygiene:** `.env` and `*.sqlite*` are gitignored; credentials come solely from environment variables.

---

## 8. Test Suite (`18/18 Passing · 168 Assertions · 100.0% Coverage`)

| Test Area | What It Verifies |
| --- | --- |
| **TenureCalculator (Unit)** | Exact 5-year anniversary (`false`), 5y+1d (`true`), leap-year Feb 29, relieving date, future joining date, all 6 tiers |
| **Auth API (Feature)** | Login success/failure, `/auth/me`, `/auth/logout`, rate limiting, `401` on protected routes |
| **Employee CRUD & Lifecycle (Feature)** | Create, idempotent UUID retry, read, update, validation (`422`), `.trim()` normalization, soft delete, restore, force delete |
| **Filter, Sort & Pagination (Feature)** | Search, status/type/work_mode/department facets, `highlighted`, `tier`, `trashed`, `sort_by`, `per_page`, `updated_since` delta sync |
| **Services & Edge Cases** | `EmployeeCacheService` hit/miss/invalidation, `EmployeeStatsService`, SQLite WAL pragmas, security headers |
