## ADDED Requirements

### Requirement: Versiones coherentes de la release

La candidata 1.4.0 SHALL instalar Drupal 11.4.14 y CiviCRM 6.20.2 desde `composer.lock`, con las tres piezas de CiviCRM alineadas y las versiones declaradas en `release.json` verificadas.

#### Scenario: Comprobación de manifiestos

- **WHEN** se ejecuta `composer test:versions` sobre la candidata
- **THEN** la comprobación devuelve `v1.4.0-drupal11.4.14-civicrm6.20.2`.

### Requirement: Claves de CiviCRM desde el entorno

El servicio web SHALL aceptar las claves de cifrado y firma de CiviCRM desde el entorno de despliegue, respetando las constantes ya definidas.

#### Scenario: Migración con claves configuradas

- **WHEN** la instancia recibe `CIVICRM_CRED_KEYS` y `CIVICRM_SIGN_KEYS` con los valores del sitio
- **THEN** CiviCRM puede cargar las claves sin cambios manuales dentro del contenedor.

### Requirement: Aceptación previa al despliegue

La candidata SHALL superar el build Docker y un ensayo de migración y restauración en staging antes de publicarse en producción.

#### Scenario: Migración de un sitio existente

- **WHEN** se instalan las dependencias y se aplican las migraciones sobre la copia restaurada
- **THEN** Drupal y CiviCRM arrancan, Webform puede enviar un formulario integrado y las instalaciones con La Clota mantienen operativas sus reservas.
