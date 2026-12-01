## Context

La candidata parte de `08fcc4b` de `origin/production` para incorporar el cambio a Olivero, la protección contra reinstalación y el módulo de La Clota. Verificar el commit realmente desplegado antes del ensayo. Los despliegues derivados pueden usar una imagen base o una revisión diferente.

## Goals / Non-Goals

- Pasar a versiones estables de Drupal y Webform y actualizar CiviCRM a su línea estable 6.20.
- Conservar PHP 8.3.36 y MariaDB 10.11 para validar las migraciones de aplicación.

## Decisions

| Componente | Base | Candidata |
| --- | --- | --- |
| Drupal y herramientas de core | 11.4.0-rc2 en core | 11.4.14 |
| CiviCRM core, integración Drupal y paquetes | 6.15.5 | 6.20.2 |
| Webform | 6.3.0-rc2 | 6.3.1 |
| Webform CiviCRM | 6.3.3 | 6.3.6 |
| Drush | 13.7.4 | 13.8.1 |

Usar restricciones estables para Drupal, Webform y CiviCRM, acotadas a los minors previstos para core y Webform. PHP 8.3.36 en `config.platform.php` hace reproducible la selección de dependencias en equipos con un PHP más reciente. Actualizar ese valor junto con la imagen PHP en futuros lotes.

Comprobar las notas oficiales de los saltos intermedios de CiviCRM y del parche de Drupal. [Releases de CiviCRM](https://download.civicrm.org/release/), [Drupal 11.4.14](https://www.drupal.org/project/drupal/releases/11.4.14), [Webform 6.3.1](https://www.drupal.org/project/webform/releases/6.3.1), [Webform CiviCRM 6.3.6](https://www.drupal.org/project/webform_civicrm/releases/6.3.6).

### Preparación de la migración

1. Conservar las claves existentes de cada sitio. Si faltan, generar claves únicas y configurar `CIVICRM_CRED_KEYS` y `CIVICRM_SIGN_KEYS` como secretos del entorno antes del ensayo. Compose las pasa al contenedor y las plantillas respetan las constantes ya definidas. `cv upgrade:db` bloquea la migración sin una clave de cifrado válida. [Gestión de claves de CiviCRM](https://docs.civicrm.org/sysadmin/en/latest/setup/secret-keys/)
2. Desde el sitio restaurado, ejecutar `cv upgrade:db` con `cv` disponible en el entorno de mantenimiento. Luego ejecutar `drush updatedb`, `cv flush` y `drush cr`. Revisar extensiones activas, la reconstrucción del índice de contactos y su duración, y los avisos previos del migrador.
3. Confirmar que no quedan actualizaciones pendientes y verificar los flujos funcionales del ciclo de plataforma. Usar datos de ensayo para Webform, correo, integraciones y reservas.

### Evidencia local

- Validación estricta de Composer y OpenSpec, comprobación de la etiqueta, sintaxis PHP y renderizado de Compose correctos. La instalación limpia desde el lockfile ejecutó los plugins, compiló los recursos de CiviCRM y aplicó el parche local de `opendir`.
- En una base aislada con PHP 8.5.4 y MariaDB 11.8.6, se restauró un sitio inicial con Drupal, CiviCRM, Webform y el módulo de La Clota. Se completaron las migraciones a Drupal 11.4.14 y CiviCRM 6.20.2 y se comprobó la conservación de un contacto y un archivo de prueba. La restauración del respaldo con el código anterior recuperó las versiones de origen y el mismo contacto.
- El daemon de Docker denegó el acceso local. El build con PHP 8.3.36 y la validación en staging con la topología, extensiones y datos del sitio desplegado siguen pendientes.

## Risks / Trade-offs

- Composer pasa de 89 avisos a 4 en la candidata. CiviCRM 6.20.2 limita PhpSpreadsheet a `^5 < 5.10`. El lockfile selecciona 5.9.0, que mantiene cuatro avisos. Se conserva la configuración previa de Composer y el lote queda pendiente de evaluar los avisos y sus mitigaciones antes de promover la imagen. [CVE-2026-108357](https://github.com/advisories/GHSA-rxj4-h86g-25gc), [CVE-2026-108358](https://github.com/advisories/GHSA-3x94-m842-937c), [CVE-2026-108359](https://github.com/advisories/GHSA-j2w7-387v-m2rq), [CVE-2026-108360](https://github.com/advisories/GHSA-2phh-27fw-q4gc)
- El salto agrega cambios de esquema de releases intermedias. Restaurar las bases y los archivos juntos en staging, ensayar las actualizaciones de CiviCRM y Drupal, y verificar las extensiones activas, Webform y las reservas de La Clota donde esté habilitado.
- Si falla una migración o una prueba crítica, mantener pausadas las escrituras y recuperar el commit o la imagen anterior junto con los datos del punto de restauración.
