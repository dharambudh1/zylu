#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BACKEND_DIR="$ROOT_DIR/zylu_backend"
FRONTEND_DIR="$ROOT_DIR/zylu_frontend"
MAX_LOC=200

check_loc() {
  echo "==> Checking <= ${MAX_LOC} LOC per authored source file"
  local failed=0

  if [ -d "$BACKEND_DIR" ]; then
    while IFS= read -r file; do
      local count
      count="$(wc -l < "$file" | tr -d ' ')"
      if [ "$count" -gt "$MAX_LOC" ]; then
        echo "  FAIL (${count} LOC): $file"
        failed=1
      fi
    done < <(find "$BACKEND_DIR/app" "$BACKEND_DIR/database" "$BACKEND_DIR/routes" "$BACKEND_DIR/tests" -type f -name '*.php' 2>/dev/null | sort)
  fi

  if [ -d "$FRONTEND_DIR" ]; then
    while IFS= read -r file; do
      local count
      count="$(wc -l < "$file" | tr -d ' ')"
      if [ "$count" -gt "$MAX_LOC" ]; then
        echo "  FAIL (${count} LOC): $file"
        failed=1
      fi
    done < <(find "$FRONTEND_DIR/lib" "$FRONTEND_DIR/test" -type f -name '*.dart' 2>/dev/null | sort)
  fi

  if [ "$failed" -ne 0 ]; then
    echo "FAIL: One or more files exceed ${MAX_LOC} LOC."
    exit 1
  fi
  echo "PASS: All authored files are <= ${MAX_LOC} LOC."
}

check_backend() {
  echo "==> Verifying zylu_backend (Pint, Larastan max, Pest 100%)"
  (
    if [ -d "/opt/homebrew/opt/php@8.5/bin" ]; then
      export PATH="/opt/homebrew/opt/php@8.5/bin:$PATH"
    fi
    cd "$BACKEND_DIR"
    ./vendor/bin/pint --test
    ./vendor/bin/phpstan analyse --memory-limit=2G
    if php -m | grep -qi '^pcov$'; then
      ./vendor/bin/pest --coverage --min=100
    else
      XDEBUG_MODE=coverage ./vendor/bin/pest --coverage --min=100
    fi
  )
}

check_frontend() {
  echo "==> Verifying zylu_frontend (format, analyze, tests, 100% LCOV)"
  (
    cd "$FRONTEND_DIR"
    dart format --output=none --set-exit-if-changed lib test
    flutter analyze
    flutter test --coverage
    python3 "$ROOT_DIR/scripts/check_coverage.py" coverage/lcov.info 100
  )
}

case "${1:-all}" in
  --loc-only) check_loc ;;
  --backend) check_backend ;;
  --frontend) check_frontend ;;
  all)
    check_loc
    check_backend
    check_frontend
    ;;
  *)
    echo "Usage: $0 [all|--loc-only|--backend|--frontend]"
    exit 2
    ;;
esac
