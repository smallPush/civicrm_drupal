## Why

El commit `08fcc4b` fija Drupal 11.4.0-rc2, Webform 6.3.0-rc2 y CiviCRM 6.15.5. La auditoría inicial de Composer devuelve 89 avisos en 20 paquetes.

## What Changes

- Preparar la release 1.4.0 con Drupal 11.4.14 y CiviCRM 6.20.2, junto con Webform y la integración Webform CiviCRM.
- Alinear la resolución de Composer con PHP 8.3.36, la versión del Dockerfile.
- Leer las claves de cifrado y firma de CiviCRM desde el entorno para permitir la migración.
- Registrar las verificaciones y los avisos que deben revisarse antes del despliegue.

## Capabilities

### New Capabilities

- `platform-release`: versiones y criterios de aceptación de la release 1.4.0.

### Modified Capabilities

Ninguna.

## Impact

El lockfile actualiza dependencias compartidas de Drupal y CiviCRM. La candidata requiere ensayar las migraciones de ambas aplicaciones sobre datos restaurados antes de promoverla a producción.
