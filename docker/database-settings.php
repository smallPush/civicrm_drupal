<?php

$databaseEnvironment = [
  'database' => ['NAME', 'drupal_civicrm'],
  'username' => ['USER', 'drupal'],
  'password' => ['PASSWORD', 'drupalpassword'],
  'host' => ['HOST', 'db'],
  'port' => ['PORT', '3306'],
];

$drupalDatabase = [
  'driver' => 'mysql',
  'namespace' => 'Drupal\\Core\\Database\\Driver\\mysql',
];
$civicrmDatabase = $drupalDatabase;
foreach ($databaseEnvironment as $field => [$suffix, $default]) {
  $drupalValue = getenv('DB_' . $suffix);
  $civicrmValue = getenv('CIVICRM_DB_' . $suffix);
  $drupalDatabase[$field] = $drupalValue !== FALSE && $drupalValue !== '' ? $drupalValue : $default;
  $civicrmDatabase[$field] = $civicrmValue !== FALSE && $civicrmValue !== '' ? $civicrmValue : $drupalDatabase[$field];
}

return [$drupalDatabase, $civicrmDatabase];
