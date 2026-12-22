# Zylu Employee Management

Full-stack **offline-first Employee Management** application built with **Laravel 13 (PHP 8.5)** + **SQLite (WAL)** + **Sanctum** (`zylu_backend/`) and **Flutter 3.50** + **GetX** + **Clean Architecture** + **offline-first SQLite** (`zylu_frontend/`).

## Structure

```text
zylu/
├── SPEC.md                     # Functional & technical specification
├── README.md                   # Quick-start guide
├── docs/
│   └── HOSTING_AND_SECURITY.md # TLS, Caddy, Sanctum, SQLite WAL backup guide
├── scripts/
│   ├── verify_all.sh           # Automated quality gate (LOC, lint, analyze, coverage)
│   └── check_coverage.py       # Pure-Python LCOV threshold checker
├── zylu_backend/               # Laravel 13 + Sanctum + Larastan max + Pint + Pest (100%)
└── zylu_frontend/              # Flutter 3.50 + GetX + offline-first SQLite + 5 languages
```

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

## Key Features

- **Full CRUD + Soft Delete + Trash + Restore + Force Delete** with server & offline pagination.
- **Exact-date 5-year Green Highlight + Trophy Tiers**:
  - Active employees strictly `> 5 years` (exact 5th anniversary & Feb 29 leap-year safe) highlight in **Emerald green**.
  - Tiers: **Veteran** (`>5–8y`, Emerald/Bronze trophy), **Pillar** (`>8–12y`, Silver trophy), **Legend** (`>12y`, Ionio Gold `#D4AF37` trophy).
- **Offline-First Sync Engine**: SQLite local source of truth, outbox mutations, smart error classification (`429 Retry-After`, `422` stop, `409` LWW merge, `401` pause without data loss), exponential backoff + jitter, `AppLifecycleState.resumed` flush, and **Auto / Online / Offline / Flaky** network simulator.
- **Multi-Theme & 5 Indian Languages**: System / Light / Dark + **English, Hindi (हिन्दी), Telugu (తెలుగు), Tamil (தமிழ்), Kannada (ಕನ್ನಡ)**.
- **Design**: `ionio.ai`-inspired ink/gold palette and **Hugeicons** throughout.
- **Clean Architecture & Strict Limits**: Every authored source file is `<= 200 LOC`.

## Verify Quality Gates

```bash
bash scripts/verify_all.sh --loc-only
bash scripts/verify_all.sh --backend
bash scripts/verify_all.sh --frontend
```
