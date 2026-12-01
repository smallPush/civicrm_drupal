## Why

La candidata 1.4.0 ya pasó un ensayo local con datos sintéticos. Antes de promoverla, quedan por verificar la imagen de producción, los cuatro avisos residuales de PhpSpreadsheet y los controles efectivos en Dokploy. La revisión asistida por IA puede acelerar la lectura de código y la clasificación de resultados cuando cada conclusión se comprueba con evidencias.

## What Changes

- Definir una revisión de seguridad inicial para 1.4.0 y un proceso repetible para futuras releases, PR relevantes y avisos urgentes.
- Combinar el análisis asistido por IA con comprobaciones reproducibles y revisión humana de los hallazgos.
- Establecer qué evidencias deben acompañar la decisión de despliegue y cómo se gestionan los riesgos pendientes.

## Capabilities

### New Capabilities

- `platform-security-verification`: revisión defensiva asistida por IA de código, dependencias, imagen y configuración efectiva.

### Modified Capabilities

Ninguna.

## Impact

Abarca Drupal, CiviCRM, Webform, módulos propios, Docker, GitHub Actions y Dokploy. El primer informe alimentará la decisión de promoción del [lote 1.4.0](../upgrade-drupal-civicrm-stable/tasks.md).
