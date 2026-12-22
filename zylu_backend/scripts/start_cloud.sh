#!/bin/sh
set -eu

DB_PATH="${DB_DATABASE:-/var/www/html/database/database.sqlite}"
mkdir -p "$(dirname "$DB_PATH")" storage/logs storage/framework/cache storage/framework/sessions storage/framework/views bootstrap/cache

if [ ! -f "$DB_PATH" ]; then
  touch "$DB_PATH"
fi

if [ -z "${APP_KEY:-}" ]; then
  echo "WARNING: APP_KEY is empty; generating an ephemeral key. Set APP_KEY in your host env vars!"
  APP_KEY="$(php artisan key:generate --show --no-interaction)"
  export APP_KEY
elif [ "${APP_KEY#base64:}" = "$APP_KEY" ]; then
  APP_KEY="base64:$(php -r 'echo base64_encode(hash("sha256", getenv("APP_KEY"), true));')"
  export APP_KEY
fi

php artisan config:clear --no-interaction
php artisan migrate --force --seed --no-interaction
php artisan config:cache --no-interaction
php artisan route:cache --no-interaction

PORT="${PORT:-10000}"
echo "Starting Zylu API on 0.0.0.0:${PORT}..."
exec php -S "0.0.0.0:${PORT}" -t public public/index.php
