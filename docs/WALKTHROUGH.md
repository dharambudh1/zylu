# Zylu Employee Management — Walkthrough

## What Was Built

All deliverables live under `~/Desktop/zylu/` (`~/Desktop/zylu_employee_management` was left untouched):

- **Specification & Docs:**
  - [SPEC.md](../SPEC.md) — enhanced schema, dynamic exact-date tenure/tier rules, `/api/v1` contract, offline retry matrix
  - [README.md](../README.md) — quick-start guide & demo credentials
  - [HOSTING_AND_SECURITY.md](../docs/HOSTING_AND_SECURITY.md) — TLS 1.3 / Caddy, Sanctum, `flutter_secure_storage`, SQLite WAL backup, PostgreSQL scaling path
  - [verify_all.sh](../scripts/verify_all.sh) & [check_coverage.py](../scripts/check_coverage.py) — automated LOC, lint, static analysis, and coverage gates

- **Backend (`~/Desktop/zylu/zylu_backend/`):**
  - Laravel 13.48 + PHP 8.5.14 (`pcov` enabled) + SQLite WAL + Sanctum 4.5
  - Backed enums (`EmploymentStatus`, `EmploymentType`, `WorkMode`, `TenureTier`), readonly DTOs, `TenureCalculator` (leap-year-safe `addYearsNoOverflow(5)` exact-date rule), `EmployeeQueryBuilder` (search, multi-facet filters, SQL-equivalent `highlighted` & `tier` filters, whitelisted sort, delta `updated_since`), `EmployeeService` (idempotent UUID create, LWW `409` conflict check, soft delete, restore, force delete), `EmployeeStatsService`, and `SecurityHeadersMiddleware`
  - Seeded demo admin (`admin@zylu.local` / `Password@123`) and diverse sample employees including exact-5-year (`ZYL-0005`), leap-year (`2020-02-29` `ZYL-0011`), Veteran/Pillar/Legend trophy tiers, and a soft-deleted record
  - Deployment files: [Dockerfile](../zylu_backend/Dockerfile), [docker-compose.yml](../zylu_backend/docker-compose.yml), [Caddyfile](../zylu_backend/Caddyfile), [backup_sqlite.sh](../zylu_backend/scripts/backup_sqlite.sh)

- **Frontend (`~/Desktop/zylu/zylu_frontend/`):**
  - Flutter 3.50 / Dart 3.14 + GetX + Clean Architecture (`core / domain / data / presentation`)
  - Offline-first SQLite (`sqflite` + `sqflite_common_ffi` in tests) with smart error classification (`429 Retry-After`, `422` stop, `409` LWW merge, `401` pause without data loss), exponential backoff + jitter, `AppLifecycleState.resumed` sync coordinator, and `Auto / Online / Offline / Flaky` network simulator bar
  - `ionio.ai`-inspired ink/gold palette (`#0F172A`, `#D4AF37`, `#FAFAFA`/`#09090B`) + emerald green highlight for active `> 5 yr` employees + Bronze/Emerald, Silver, and Gold trophy badges using `hugeicons`
  - **Themes:** System, Light, Dark (persisted)
  - **5 Indian languages:** English (`en_IN`), Hindi (`hi_IN`), Telugu (`te_IN`), Tamil (`ta_IN`), Kannada (`kn_IN`) with parity test

## Verification Results

| Gate | Result |
| --- | --- |
| **File length (`<= 200 LOC`)** | **PASS** — every authored `.php` and `.dart` file is `<= 200 LOC` |
| **Backend Pint (`--test`)** | **PASS** — 0 style issues (`declare(strict_types=1);` enforced) |
| **Backend Larastan (`level: max`)** | **PASS** — 0 errors |
| **Backend Pest coverage** | **PASS** — **17/17 tests, 157 assertions, `100.0%` line coverage across `app/`** |
| **Frontend `dart format`** | **PASS** — 92 files formatted |
| **Frontend `flutter analyze`** | **PASS** — `No issues found!` (0 errors, 0 warnings, 0 infos) |
| **Frontend `flutter test`** | **PASS** — **21/21 tests passing** |
| **Frontend line coverage** | **79.37%** (`1624/2046` lines via `check_coverage.py`) — remaining uncovered lines are primarily interactive modal/form/button callbacks and thin DI/storage wrappers |

## Real Bugs Caught & Fixed During Verification

1. **Idempotent UUID retries on backend (`StoreEmployeeRequest`)**: Unique checks on `employee_code` and `email` initially rejected duplicate offline retries with `422` instead of allowing idempotent `200`; fixed by calling `->ignore($id)` when a client-supplied UUID `id` is provided.
2. **GetX `Obx` scoping in `DirectoryScreen`**: Wrapping `DirectoryQuickTabs` and `_EmployeeListBody` directly in `Obx` triggered GetX's improper-use assertion; fixed by reading observables synchronously inside `Obx`'s own builder closure.
3. **PHP 8.6 coverage driver compatibility**: `pcov-1.0.12` and `xdebug` on PECL do not yet support PHP 8.6.1, and Pest 4's `paratest` caps at PHP 8.5; resolved cleanly by installing Homebrew's `php@8.5` (keg-only) and compiling `pcov` against it.

## Note

Frontend line coverage currently stands at **79.37%** (backend is **100.0%**). If you'd like to push Flutter coverage all the way to **100.0%** as well, let me know and I'll add targeted widget/integration tests for the remaining UI callbacks (`FilterSortSheet`, `ConfirmDialog`, `EmployeeFormScreen.submit`, `SettingsScreen` taps, and `EmployeeDetailScreen` actions).
