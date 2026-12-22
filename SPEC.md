# Zylu Employee Management — Functional & Technical Specification

Version: `1.0.0`  
Status: Approved Baseline

## 1. Purpose

Zylu Employee Management is an AI-native, specification-driven full-stack application for managing an organization's employee directory with:

- **Backend (`zylu_backend/`)**: Laravel 13 (PHP 8.6), SQLite (WAL mode, portable Eloquent schema), Laravel Sanctum bearer token auth, strict static analysis (Larastan level `max`), Laravel Pint (`declare_strict_types: true`), and Pest 100% line coverage on `app/`.
- **Frontend (`zylu_frontend/`)**: Flutter 3.50 (Dart 3.14), GetX state management/DI/routing, Clean Architecture, offline-first SQLite cache & outbox (`sqflite` + `sqflite_common_ffi`), smart retries with exponential backoff + jitter, LWW + tombstone conflict resolution, `ionio.ai`-inspired Light/Dark/System themes, Hugeicons, and 5 Indian languages.

## 2. Employee Data Model

### 2.1 Persisted Columns (`employees`)

| Column | Type | Rules |
| --- | --- | --- |
| `id` | `uuid` (`string(36)`) | PK, client-generatable UUIDv4 for offline idempotency |
| `employee_code` | `string(32)` | Required, unique, normalized uppercase (e.g. `ZYL-0001`) |
| `photo_url` | `string(2048)` | Optional, validated `http`/`https` URL |
| `first_name` | `string(80)` | Required, trimmed |
| `last_name` | `string(80)` | Required, trimmed |
| `email` | `string(255)` | Required, unique, normalized lowercase |
| `phone_number` | `string(24)` | Optional, international phone pattern |
| `designation` | `string(120)` | Required |
| `department` | `string(100)` | Required, indexed |
| `total_experience_months` | `unsignedInteger` | Required, `>= 0`, `>= relevant_experience_months` |
| `relevant_experience_months` | `unsignedInteger` | Required, `>= 0`, `<= total_experience_months` |
| `joining_date` | `date` (`YYYY-MM-DD`) | Required, indexed |
| `resignation_date` | `date` | Optional, `>= joining_date` |
| `relieving_date` | `date` | Optional, `>= resignation_date` (if set) and `>= joining_date` |
| `employment_status` | `string(32)` | Required enum, indexed |
| `employment_type` | `string(32)` | Required enum, indexed |
| `work_location` | `string(120)` | Optional |
| `work_mode` | `string(16)` | Optional enum, indexed |
| `notes` | `text` | Optional (`max:1000`) |
| `client_updated_at` | `timestamp` (UTC) | Optional client timestamp for LWW sync |
| `version` | `unsignedInteger` | Default `1`, incremented on every update |
| `created_at` | `timestamp` (UTC) | Required |
| `updated_at` | `timestamp` (UTC) | Required, indexed |
| `deleted_at` | `timestamp` (UTC) | Nullable (`SoftDeletes`), indexed |

Indexes: `employee_code` (unique), `email` (unique), `department`, `employment_status`, `employment_type`, `work_mode`, `joining_date`, `updated_at`, `deleted_at`, and composite `(employment_status, joining_date, deleted_at)`.

### 2.2 Enums

- **EmploymentStatus**: `active`, `inactive`, `serving_notice_period`, `relieved`, `terminated`, `retired`
  - Still employed: `active`, `inactive`, `serving_notice_period`
  - Ended: `relieved`, `terminated`, `retired`
- **EmploymentType**: `full_time`, `part_time`, `contractual`, `intern`, `consultant`, `freelancer`
- **WorkMode**: `onsite`, `remote`, `hybrid`
- **TenureTier** (calculated): `none`, `rising`, `established`, `veteran`, `pillar`, `legend`

### 2.3 Dynamic Calculated Fields (Never Stored in DB)

Computed on every API response by `TenureCalculator` (and mirrored offline by `EmployeeTenureCalculator`):

1. `full_name`: `trim("$first_name $last_name")`
2. `effective_end_date`: `relieving_date` if status is ended AND `relieving_date` is non-null; else `asOfDate` (start of day in `APP_TIMEZONE`, default `Asia/Kolkata`).
3. `experience_in_current_company_months`: completed calendar months between `joining_date` and `effective_end_date` (clamped to `0` if `effective_end_date < joining_date`).
4. `tenure_breakdown`: `{ years, months, days, total_days }`.
5. `is_highlighted`: `true` iff `employment_status === active` AND `effective_end_date > joining_date.addYearsNoOverflow(5)`.
   - Exact 5-year anniversary returns **`false`**.
   - Leap-year `2020-02-29` + 5 years (`addYearsNoOverflow`) = `2025-02-28`: on `2025-02-28` returns **`false`**; on `2025-03-01` returns **`true`**.
   - SQL filter equivalence: `joining_date < asOfDate.subYearsNoOverflow(5)`.
6. `tenure_tier`:
   - `none`: non-active OR `< 1 year`
   - `rising`: active, `>= 1 yr` and `< 3 yrs`
   - `established`: active, `>= 3 yrs` and `<= 5 yrs` (includes exact 5 yrs; NOT green)
   - `veteran`: active, `> 5 yrs` and `<= 8 yrs` (**Green highlight + Emerald/Bronze trophy**)
   - `pillar`: active, `> 8 yrs` and `<= 12 yrs` (**Green highlight + Silver trophy**)
   - `legend`: active, `> 12 yrs` (**Green highlight + Gold `#D4AF37` trophy**)

## 3. REST API Contract (`/api/v1`)

| Method | Path | Auth | Behavior |
| --- | --- | --- | --- |
| `GET` | `/api/v1/health` | Public | Returns `{ status: "ok", database: "ok", timestamp }` |
| `POST` | `/api/v1/auth/login` | Public (`5/min`) | Issues Sanctum bearer token + user |
| `POST` | `/api/v1/auth/logout` | Sanctum | Revokes current token |
| `GET` | `/api/v1/auth/me` | Sanctum | Returns authenticated user |
| `GET` | `/api/v1/employees` | Sanctum | Paginated list with search, filters, whitelisted sort, `trashed`, `updated_since` delta sync |
| `GET` | `/api/v1/employees/stats` | Sanctum | KPI totals, tier counts, distinct departments |
| `GET` | `/api/v1/employees/{id}` | Sanctum | Detail view (`?with_trashed=1` supported) |
| `POST` | `/api/v1/employees` | Sanctum | Create (`201`); idempotent if UUID already exists (`200`) |
| `PUT/PATCH` | `/api/v1/employees/{id}` | Sanctum | Update with `version` bump; `409` if `client_updated_at` is older than server |
| `DELETE` | `/api/v1/employees/{id}` | Sanctum | Soft delete (`200` with deleted record) |
| `POST` | `/api/v1/employees/{id}/restore` | Sanctum | Restore soft-deleted record (`200`) |
| `DELETE` | `/api/v1/employees/{id}/force` | Sanctum | Permanent delete (`204`) |

## 4. Offline-First Sync & Retry Matrix

| Error / Condition | Classification | Client Action |
| --- | --- | --- |
| Timeout / DNS / connection refused / Offline / Flaky | Retryable | Increment `retry_count`, backoff `min(max, base * 2^attempt) + jitter`, show `Retry in Ns` |
| HTTP `408`, `500`, `502`, `503`, `504` | Retryable | Same exponential backoff with jitter |
| HTTP `429` | Retryable | Honor `Retry-After` header (seconds) if present, else backoff |
| HTTP `409` Conflict | Merge | Pull remote record and run LWW + tombstone tie-break resolver |
| HTTP `422` Validation | Non-retryable | Mark `needs_attention`, surface field errors, do NOT loop retries |
| HTTP `401` Unauthorized | Auth pause | Keep all queued mutations intact, set `sessionExpired = true`, prompt re-login |
| HTTP `400`, `403`, `404` | Non-retryable | Mark `failed` with message; user can inspect/edit/retry |

## 5. Quality Gates

- Every authored source file (`.php` in `app/database/routes/tests`, `.dart` in `lib/test`) is strictly **`<= 200 LOC`**.
- Backend: **Pint** (`--test`), **Larastan** level `max` (`0` errors), **Pest** `--coverage --min=100`.
- Frontend: **`dart format`**, **`flutter analyze`** (`0` errors, `0` warnings, `0` infos), **`flutter test --coverage`** with **`100.0%`** line coverage across `lib/`.
