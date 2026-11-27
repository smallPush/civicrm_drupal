<?php
/**
 * CiviCRM Configuration File
 * Reads per-site configuration from the environment.
 */
define('CIVICRM_UF', 'Drupal8');
if (!defined('CIVICRM_UF_BASEURL')) {
  $civicrm_base_url = getenv('CIVICRM_UF_BASEURL');
  if (!$civicrm_base_url && !empty($_SERVER['HTTP_HOST'])) {
    $forwarded_proto = $_SERVER['HTTP_X_FORWARDED_PROTO'] ?? '';
    $https = !empty($_SERVER['HTTPS']) && $_SERVER['HTTPS'] !== 'off';
    $scheme = $forwarded_proto ? strtok($forwarded_proto, ',') : ($https ? 'https' : 'http');
    $civicrm_base_url = $scheme . '://' . $_SERVER['HTTP_HOST'] . '/';
  }
  define('CIVICRM_UF_BASEURL', rtrim($civicrm_base_url ?: 'http://localhost/', '/') . '/');
}
global $civicrm_root;
$civicrm_root = __DIR__ . '/vendor/civicrm/civicrm-core/';

[$drupalDatabase, $civicrmDatabase] = require __DIR__ . '/docker/database-settings.php';

$mysql_dsn = static function (array $connection): string {
  return sprintf(
    'mysql://%s:%s@%s:%s/%s?new_link=true',
    rawurlencode($connection['username']),
    rawurlencode($connection['password']),
    $connection['host'],
    $connection['port'],
    rawurlencode($connection['database']),
  );
};
define('CIVICRM_DSN', $mysql_dsn($civicrmDatabase));
define('CIVICRM_UF_DSN', $mysql_dsn($drupalDatabase));

define('CIVICRM_SITE_KEY', getenv('CIVICRM_SITE_KEY') ?: 'CHANGE_ME_TO_SOMETHING_SECURE');
foreach (['CIVICRM_CRED_KEYS', 'CIVICRM_SIGN_KEYS'] as $secret_name) {
  $secret_value = getenv($secret_name);
  if (!defined($secret_name) && $secret_value) {
    define($secret_name, $secret_value);
  }
}
if (!defined('CIVICRM_DOMAIN_ID')) {
  define('CIVICRM_DOMAIN_ID', (int) (getenv('CIVICRM_DOMAIN_ID') ?: 1));
}

$civicrm_setting['core']['civicrm_env'] = 'Production';

global $civicrm_setting;
if (empty($civicrm_setting['Directory Preferences']['extensionsDir'])) {
  $civicrm_setting['Directory Preferences']['extensionsDir'] = getenv('CIVICRM_SETTING_EXTENSIONS_DIR') ?: __DIR__ . '/web/ext/';
}
if (empty($civicrm_setting['URL Preferences']['extensionsURL'])) {
  $civicrm_setting['URL Preferences']['extensionsURL'] = getenv('CIVICRM_SETTING_EXTENSIONS_URL') ?: '/ext/';
}

global $civicrm_paths;
$civicrm_paths['civicrm.root']['url'] = '/libraries/civicrm/core/';
$civicrm_paths['civicrm.packages']['url'] = '/libraries/civicrm/packages/';

if (!defined('CIVICRM_TEMPLATE_COMPILEDIR')) {
  define('CIVICRM_TEMPLATE_COMPILEDIR', __DIR__ . '/web/sites/default/files/civicrm/templates_c/');
}

$include_path = '.'           . PATH_SEPARATOR .
                $civicrm_root . PATH_SEPARATOR .
                $civicrm_root . DIRECTORY_SEPARATOR . 'packages' . PATH_SEPARATOR .
                get_include_path();
if (set_include_path($include_path) === false) {
   echo "Could not set the include path<p>";
   exit();
}

require_once 'CRM/Core/ClassLoader.php';
CRM_Core_ClassLoader::singleton()->register();
