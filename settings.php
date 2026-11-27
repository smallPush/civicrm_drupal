<?php

[$drupalDatabase, $civicrmDatabase] = require __DIR__ . '/docker/database-settings.php';
$databases['default']['default'] = $drupalDatabase;
if ($drupalDatabase !== $civicrmDatabase) {
  $databases['civicrm']['default'] = $civicrmDatabase;
}

$settings['hash_salt'] = getenv('DRUPAL_HASH_SALT') ?: 'CHANGE_ME_TO_SOMETHING_RANDOM_AND_SECURE';

$settings['update_free_access'] = FALSE;

$settings['file_public_path'] = 'sites/default/files';
$settings['file_private_path'] = 'sites/default/files/private';
$settings['file_temp_path'] = '/tmp';

$settings['config_sync_directory'] = __DIR__ . '/web/sites/default/files/config_sync';
