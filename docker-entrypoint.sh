#!/usr/bin/env bash
set -e

FILES_DIR="/var/www/html/web/sites/default/files"
mkdir -p "$FILES_DIR" \
         "$FILES_DIR/civicrm/templates_c" \
         "$FILES_DIR/civicrm/upload" \
         "$FILES_DIR/civicrm/custom" \
         "$FILES_DIR/civicrm/ConfigAndLog" \
         "$FILES_DIR/private" \
         "$FILES_DIR/config_sync"

chown -R www-data:www-data "$FILES_DIR"
chmod -R u+rwX,g+rwX "$FILES_DIR"

SITE_URI="${CIVICRM_UF_BASEURL:-${DRUSH_OPTIONS_URI:-http://localhost:8080}}"

drush() {
  runuser -u www-data -- /var/www/html/vendor/bin/drush --uri="$SITE_URI" "$@"
}

drupal_is_installed() {
  local bootstrap_status
  bootstrap_status="$(drush status --field=bootstrap 2>/dev/null)" &&
    [[ "$bootstrap_status" == "Successful" ]]
}

# Wait for database connection if DB_HOST and DB_USER are set
if [ -n "${DB_HOST:-}" ] && [ -n "${DB_USER:-}" ]; then
  echo "Checking database connection to ${DB_HOST}:${DB_PORT:-3306}..."
  MAX_RETRIES=30
  RETRY_COUNT=0
  until mariadb-admin ping -h"${DB_HOST}" -P"${DB_PORT:-3306}" -u"${DB_USER}" -p"${DB_PASSWORD}" --silent 2>/dev/null || [ $RETRY_COUNT -eq $MAX_RETRIES ]; do
    echo "Waiting for database connection ($RETRY_COUNT/$MAX_RETRIES)..."
    sleep 2
    RETRY_COUNT=$((RETRY_COUNT + 1))
  done

  if [ $RETRY_COUNT -eq $MAX_RETRIES ]; then
    echo "Warning: Database connection timed out. Proceeding anyway..."
  fi
fi

PAGE_CACHE_MAX_AGE="${DRUPAL_PAGE_CACHE_MAX_AGE:-900}"

if ! drupal_is_installed; then
  if [[ "${DRUPAL_AUTO_INSTALL:-0}" != "1" ]]; then
    echo "Drupal bootstrap failed. Set DRUPAL_AUTO_INSTALL=1 only to provision a new site." >&2
    exit 1
  fi

  # Serialize installers that share this volume and recheck after acquiring the lock.
  exec {install_lock}<"$FILES_DIR"
  if ! flock -xn "$install_lock"; then
    echo "Another process is provisioning Drupal on this files volume." >&2
    exit 1
  fi

  if ! drupal_is_installed; then
    admin_password="${ADMIN_PASSWORD:-}"
    if [[ ${#admin_password} -lt 16 || -z "${admin_password//[[:space:]]/}" ]]; then
      echo "Provide a unique ADMIN_PASSWORD of at least 16 characters for the initial installation." >&2
      exit 1
    fi

    # Query the same site and database configuration used by site:install.
    if ! table_count="$(drush sql:query \
      'SELECT IF(DATABASE() IS NULL, -1, COUNT(*)) FROM information_schema.tables WHERE table_schema = DATABASE();' \
      --extra=--skip-column-names 2>/dev/null)" || [[ "$table_count" != "0" ]]; then
      echo "Drupal bootstrap failed and a database without tables or views could not be confirmed. Installation refused." >&2
      exit 1
    fi

    echo "Installing Drupal with the civicrm_secure profile..."
    drush site:install civicrm_secure \
      --site-name="${SITE_NAME:-My Drupal Site}" \
      --account-name="${ADMIN_USER:-admin}" \
      --account-pass="$admin_password" \
      -y
    unset admin_password
  fi
  exec {install_lock}<&-
else
  echo "Drupal site is already installed."
fi
unset ADMIN_PASSWORD

echo "Applying performance settings (page_cache_max_age=${PAGE_CACHE_MAX_AGE}, css/js preprocess=1)..."
drush cset system.performance cache.page.max_age "${PAGE_CACHE_MAX_AGE}" -y || true
drush cset system.performance css.preprocess 1 -y || true
drush cset system.performance js.preprocess 1 -y || true
echo "Rebuilding cache on deployment..."
drush cr || true

# Ensure CiviCRM directory permissions after cache rebuild
mkdir -p "$FILES_DIR/civicrm/templates_c"
chown -R www-data:www-data "$FILES_DIR/civicrm"
chmod -R u+rwX,g+rwX "$FILES_DIR/civicrm"

exec "$@"
