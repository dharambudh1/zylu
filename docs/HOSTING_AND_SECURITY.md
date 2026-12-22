# Hosting, Connectivity & Security Guide

## 1. Environment Topology

| Environment | API Base URL | Database | Transport |
| --- | --- | --- | --- |
| Local (iOS Simulator / macOS) | `http://127.0.0.1:8000/api/v1` | SQLite WAL (`database/database.sqlite`) | HTTP (dev only) |
| Local (Android Emulator) | `http://10.0.2.2:8000/api/v1` | SQLite WAL | HTTP (dev only) |
| Production | `https://api.your-domain.com/api/v1` | SQLite WAL + Litestream (or PostgreSQL) | HTTPS (TLS 1.3 via Caddy) |

Override the Flutter endpoint at build/run time:

```bash
flutter run --dart-define=API_BASE_URL=https://api.your-domain.com/api/v1
```

## 2. Transport & Client Security

- **TLS 1.2/1.3 & HSTS**: The bundled `Caddyfile` terminates HTTPS automatically with Let's Encrypt and enforces HSTS.
- **Certificate Pinning Hook**: `ApiClient` supports optional SHA-256 leaf/SPKI certificate pinning via `--dart-define=SSL_PIN_SHA256=...` for high-security deployments.
- **Secure Token Storage**: Sanctum bearer tokens live exclusively in `flutter_secure_storage` (iOS/macOS Keychain, Android Keystore-backed storage). Never stored in `SharedPreferences` or logged.
- **Offline Auth Pause**: On HTTP `401`, the sync engine pauses without discarding pending offline mutations, prompting the user to re-authenticate before flushing.

## 3. Backend Security Controls

- **Laravel Sanctum** token auth with configurable expiry (`SANCTUM_EXPIRATION`, default 7 days).
- **Security Headers Middleware** on every response: `X-Content-Type-Options: nosniff`, `X-Frame-Options: DENY`, `Referrer-Policy: strict-origin-when-cross-origin`, `Permissions-Policy`, and `Strict-Transport-Security` (when HTTPS).
- **CORS Whitelist** driven by `CORS_ALLOWED_ORIGINS` (no wildcard credentials).
- **Rate Limiting**: `throttle:api` (`60 req/min`) and `throttle:auth` (`5 req/min`), emitting `429` + `Retry-After` honored automatically by the Flutter retry policy.
- **Input & Query Safety**: Strict `FormRequest` validation, `$fillable` mass-assignment allowlist, parameterized Eloquent queries, whitelisted `sort_by`, and UUIDv4 primary keys (no sequential ID enumeration).
- **Secrets Hygiene**: `.env` is gitignored; demo admin credentials are seeded strictly from `.env` config (`DEMO_ADMIN_EMAIL` / `DEMO_ADMIN_PASSWORD`) and never hardcoded in controllers.

## 4. SQLite Persistence & Backup Strategy

- SQLite is configured with `PRAGMA journal_mode=WAL;`, `PRAGMA foreign_keys=ON;`, and `PRAGMA busy_timeout=5000;` for safe concurrent reads/writes.
- **Backups**: Run `zylu_backend/scripts/backup_sqlite.sh` via cron (atomic `sqlite3 .backup` snapshot, zero corruption while live) with 14-day retention.
- **Scaling Path**: All migrations use database-agnostic Eloquent Schema Builder types. Moving to managed PostgreSQL for multi-node HA only requires changing `DB_CONNECTION=pgsql` and connection credentials in `.env`.
