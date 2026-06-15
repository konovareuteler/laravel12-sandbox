
FROM php:8.4-fpm-alpine

# Runtime-Libs
RUN apk add --no-cache \
      libzip \
      libpng \
      icu-libs \
      git \
      unzip \
      mysql-client \
    && apk add --no-cache --virtual .build-deps \
      libzip-dev \
      libpng-dev \
      icu-dev \
    && docker-php-ext-install \
         zip \
         pdo_mysql \
         gd \
         intl \
         bcmath \
         opcache \
    && apk del .build-deps

# Composer
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

RUN addgroup -g 1000 -S app && adduser -u 1000 -S app -G app

WORKDIR /app
USER app

EXPOSE 8080

CMD ["php", "/app/artisan", "serve", "--host=0.0.0.0", "--port=8080"]
