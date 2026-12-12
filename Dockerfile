FROM php:8.5.13-apache

# Install required packages and PHP extensions for Drupal and CiviCRM
RUN apt-get update && apt-get install -y \
    libpng-dev \
    libjpeg-dev \
    libpq-dev \
    libzip-dev \
    libicu-dev \
    libfreetype6-dev \
    curl \
    git \
    unzip \
    mariadb-client \
    wget \
    && rm -rf /var/lib/apt/lists/*

# Configure and install PHP extensions
RUN docker-php-ext-configure gd --with-freetype --with-jpeg \
    && docker-php-ext-install -j$(nproc) gd pdo_mysql mysqli pdo_pgsql zip intl bcmath

# Enable Apache modules and set a default server name for container logs
RUN a2enmod rewrite \
    && printf 'ServerName localhost\n' > /etc/apache2/conf-available/servername.conf \
    && a2enconf servername

# Install Composer
COPY --from=composer:2.11.3 /usr/bin/composer /usr/local/bin/composer

# Apply the security baseline even when deployed without the host bind mount.
COPY docker/php-security.ini /usr/local/etc/php/conf.d/zz-security.ini
COPY docker/php-opcache.ini /usr/local/etc/php/conf.d/zz-opcache.ini
COPY docker/apache-prefork.conf /etc/apache2/conf-enabled/zz-prefork-budget.conf
COPY docker/apache-login-entry.conf /etc/apache2/conf-enabled/zz-login-entry.conf

# Set default PHP memory limit for Drupal, CiviCRM, and Drush to 512 mg as requested.
RUN echo 'memory_limit = 512M' > /usr/local/etc/php/conf.d/memory-limit.ini

# Set working directory
WORKDIR /var/www/html

# Copy dependency metadata and patches before install so Docker builds are reproducible.
COPY composer.json composer.lock ./
COPY patches ./patches

# Allow CiviCRM composer plugins and install dependencies
RUN composer config allow-plugins.cweagans/composer-patches true \
    && composer config allow-plugins.civicrm/composer-compile-plugin true \
    && composer config allow-plugins.civicrm/composer-downloads-plugin true \
    && composer config allow-plugins.civicrm/civicrm-asset-plugin true \
    && composer config allow-plugins.dealerdirect/phpcodesniffer-composer-installer true \
    && composer config allow-plugins.phpstan/extension-installer true \
    && composer install --no-dev --no-interaction 

# Ship matching translations and seed data for the installer.
RUN CIVICRM_VERSION="$(composer show civicrm/civicrm-core --format=json | php -r '$data = json_decode(stream_get_contents(STDIN), true); echo $data["versions"][0];')" \
    && curl -fsSL "https://download.civicrm.org/civicrm-${CIVICRM_VERSION}-l10n.tar.gz" -o /tmp/civicrm-l10n.tar.gz \
    && tar -xzf /tmp/civicrm-l10n.tar.gz --strip-components=1 -C vendor/civicrm/civicrm-core \
          --wildcards civicrm/l10n 'civicrm/sql/civicrm_data.*.mysql' 'civicrm/sql/civicrm_acl.*.mysql' \
    && rm /tmp/civicrm-l10n.tar.gz

# Install the CiviCRM CLI for explicit install and upgrade commands.
RUN curl -fsSL https://github.com/civicrm/cv/releases/download/v0.3.72/cv-0.3.72.phar -o /usr/local/bin/cv \
    && echo 'b543ab991d041d571f3d0091a9d9dff0bdd2da841b77225667c41a2be9769dc9  /usr/local/bin/cv' | sha256sum -c - \
    && chmod 755 /usr/local/bin/cv

# Copy application files
COPY . .
# Static endpoint for Docker/Dokploy health checks that does not depend on Drupal bootstrap.
RUN printf 'ok\n' > /var/www/html/web/healthz

# Application code stays root-owned; only persistent runtime files are writable.
RUN chmod 644 settings.php civicrm.settings.php web/sites/default/settings.php web/sites/default/civicrm.settings.php \
    && chmod 755 web/sites/default \
    && install -d -o www-data -g www-data -m 755 /var/www/html/web/sites/default/files

# Configure DocumentRoot to the web directory
ENV APACHE_DOCUMENT_ROOT=/var/www/html/web
ENV XDG_STATE_HOME=/var/www/html/web/sites/default/files/private/cv
RUN sed -ri -e 's!/var/www/html!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/sites-available/*.conf \
    && sed -ri -e 's!/var/www/!${APACHE_DOCUMENT_ROOT}!g' /etc/apache2/apache2.conf /etc/apache2/conf-available/*.conf \
    && printf '<Directory "%s/sites/default/files/private">\n    Require all denied\n</Directory>\n' "$APACHE_DOCUMENT_ROOT" \
      > /etc/apache2/conf-available/drupal-private-files.conf \
    && a2enconf drupal-private-files

COPY --chmod=755 docker/security-entrypoint.sh /usr/local/bin/security-entrypoint
ENTRYPOINT ["security-entrypoint"]
EXPOSE 80
CMD ["apache2-foreground"]
