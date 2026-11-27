#!/bin/sh
set -eu
case "${APP_ENV:-local}" in
  local) ;;
  production) php /var/www/html/docker/validate-environment.php ;;
  *) echo 'Invalid APP_ENV. Use local or production.' >&2; exit 1 ;;
esac

# Initialize only runtime directories. Never install Drupal or change its database.
if [ "$(id -u)" = 0 ]; then
  install -d -o www-data -g www-data -m 755 \
    /var/www/html/web/sites/default/files/config_sync \
    /var/www/html/web/sites/default/files/private \
    /var/www/html/web/sites/default/files/civicrm/templates_c
  install -d -o www-data -g www-data -m 700 "$XDG_STATE_HOME"
fi
exec docker-php-entrypoint "$@"
