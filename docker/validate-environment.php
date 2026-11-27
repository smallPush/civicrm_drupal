<?php

$requiredSecrets = [
  'DB_PASSWORD' => ['drupalpassword'],
  'DRUPAL_HASH_SALT' => ['CHANGE_ME_TO_SOMETHING_RANDOM_AND_SECURE'],
  'CIVICRM_SITE_KEY' => ['CHANGE_ME_TO_SOMETHING_SECURE', 'generar_clave_segura_aqui'],
  'CIVICRM_CRED_KEYS' => [],
  'CIVICRM_SIGN_KEYS' => [],
];

$invalid = [];
foreach ($requiredSecrets as $name => $placeholders) {
  $value = trim((string) getenv($name));
  if ($value === '' || in_array($value, $placeholders, TRUE)) {
    $invalid[] = $name;
  }
}

if (getenv('CIVICRM_DB_PASSWORD') === 'drupalpassword') {
  $invalid[] = 'CIVICRM_DB_PASSWORD';
}

$url = filter_var(getenv('CIVICRM_UF_BASEURL'), FILTER_VALIDATE_URL);
$parts = $url === FALSE ? [] : parse_url($url);
if (!in_array($parts['scheme'] ?? '', ['http', 'https'], TRUE)
    || isset($parts['user']) || isset($parts['query']) || isset($parts['fragment'])) {
  $invalid[] = 'CIVICRM_UF_BASEURL';
}

if ($invalid) {
  fwrite(STDERR, 'Missing or invalid production configuration: ' . implode(', ', $invalid) . PHP_EOL);
  exit(1);
}
