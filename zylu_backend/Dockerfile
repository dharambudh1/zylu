FROM php:8.5-fpm-alpine

RUN apk add --no-cache sqlite sqlite-dev libzip-dev icu-dev oniguruma-dev \
    && docker-php-ext-install pdo_sqlite opcache intl bcmath \
    && rm -rf /var/cache/apk/*

COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

WORKDIR /var/www/html
COPY composer.json composer.lock ./
RUN composer install --no-dev --no-interaction --optimize-autoloader --no-scripts

COPY . .
RUN php artisan config:cache \
    && php artisan route:cache \
    && chown -R www-data:www-data storage bootstrap/cache database

USER www-data
EXPOSE 9000
CMD ["php-fpm"]
