## Context

Base de Git verificada con `composer test:versions` en el commit `08fcc4b` de `production`. Confirmar el commit y las imágenes efectivamente desplegados al abrir cada ciclo.

| Área | Base del repositorio |
| --- | --- |
| Release | Proyecto 1.3.0 |
| Drupal | Core 11.4.0-rc2, Webform 6.3.0-rc2, Webform CiviCRM 6.3.3, SMTP 1.4.0 y Drush 13.7.4 |
| CiviCRM | Core, integración Drupal y paquetes 6.15.5, Action Provider 1.201 y Form Processor 3.3.2 |
| Tema y parches | Olivero y parche de CiviCRM para `opendir` |
| Contenedores | `php:8.3.36-apache`, `composer:2` y `mariadb:10.11`. Registrar los digests reales porque las etiquetas pueden cambiar. |
| Verificación | GitHub Actions ejecuta `composer test:versions` y `composer test:docker`. El workflow de publicación registra el digest de la imagen base en GHCR. |

## Goals / Non-Goals

- Mantener versiones estables y compatibles mediante lotes pequeños, con un historial verificable de decisiones y resultados.
- El alcance de este cambio es establecer el proceso y preparar sus primeros lotes. Cada lote tendrá su propio cambio OpenSpec y seguirá el flujo de ramas del repositorio.

## Decisions

### Ciclo mensual y vía urgente

1. Desde `develop`, comparar la release desplegada con el estado del repositorio y revisar `composer outdated --direct`, `composer outdated` y `composer audit --locked` en un entorno con acceso a los repositorios. Revisar notas oficiales, soporte, imágenes base y dependencias de CI. Para los avisos urgentes, partir de `production` con `hotfix/*` y reintegrar después en `develop`.
2. Registrar fecha, versión instalada, versión candidata, soporte, dependencias, cambios de esquema y prioridad. Preferir releases estables. Cuando un candidato quede bloqueado, registrar el motivo, el prerrequisito y la fecha para volver a revisarlo.
3. Resolver los paquetes relacionados con una actualización dirigida en `dependency/*`. Usar `composer prohibits <paquete> <versión> --tree` para explicar conflictos y probar con `composer update <paquetes> --with-all-dependencies --dry-run` antes de actualizar. Revisar todo el diff de transitivas y cualquier nueva prerelease, además del resultado de la auditoría. El proyecto permite resolver dependencias con avisos mediante `audit.block-insecure: false`, así que la resolución de Composer por sí sola resulta insuficiente.
4. Si un paquete exige un prerrequisito, introducir primero el lote habilitador o probar el conjunto como un lote inseparable si no hay combinación intermedia compatible. Tras cada release, reconstruir el inventario desde el nuevo lockfile, release e imágenes. Incorporar el resultado y los aplazamientos a la siguiente revisión.

### Primeros lotes

| Orden inicial | Objetivo | Criterio para avanzar |
| --- | --- | --- |
| 0 | Inventariar producción y ensayar backup, restauración y humo con la release actual. | Arranque y restauración probados en un entorno aislado con la misma topología de datos. |
| 1 | Salir de Drupal 11.4.0-rc2 hacia un parche estable y soportado de 11.4.x. Resolver juntos los paquetes `drupal/core-*` y comprobar Webform, Webform CiviCRM y Drush. Evaluar Webform 6.3.0-rc2 para sustituirlo por una versión estable compatible. | Composer, parches, CI y pruebas funcionales sobre datos restaurados pasan. [Release estable de Drupal 11.4.0](https://www.drupal.org/project/drupal/releases/11.4.0) |
| 2 | Seleccionar la versión estable compatible de CiviCRM y mover juntos `civicrm-core`, `civicrm-drupal-8` y `civicrm-packages`. Evaluar Action Provider, Form Processor, plugins y parches según compatibilidad. | Core e integración alineados, migraciones de CiviCRM y extensiones verificadas, y flujos CRM y Webform operativos. [Actualización de CiviCRM en Drupal](https://docs.civicrm.org/sysadmin/en/latest/upgrade/drupal8/) |
| 3 | Evaluar PHP, Composer y la cadena de build. Abrir un cambio separado para un salto de MariaDB y escoger un destino y una ruta admitidos por el proveedor. Adelantar estos lotes si bloquean un candidato prioritario. | Compatibilidad del stack completo y restauración verificadas para el destino elegido. [Requisitos PHP de Drupal](https://www.drupal.org/docs/getting-started/system-requirements/php-requirements), [requisitos de base de datos de Drupal](https://www.drupal.org/docs/getting-started/system-requirements/database-server-requirements) |

### Ensayo, despliegue y recuperación

- Validar `composer validate --strict`, `composer audit --locked`, `composer test:versions` y `composer test:docker`. Comprobar explícitamente el parche de CiviCRM en un build limpio. Actualizar `release.json` según el proceso de releases cuando cambien Drupal o CiviCRM.
- Restaurar las bases de Drupal y CiviCRM, compartidas o separadas según Dokploy, y los archivos persistentes en staging. Aislar el correo y las integraciones reales. Probar una instalación limpia cuando cambien el perfil o el arranque.
- Ensayar la secuencia indicada por las notas de las versiones objetivo. Verificar los comandos disponibles en la imagen candidata. Drupal usa `drush updatedb` para cambios de esquema. CiviCRM documenta `cv upgrade:db` o su ruta de actualización web. Confirmar cómo se ejecutarán las migraciones de extensiones. El entrypoint actual aplica ajustes y reconstruye caché, así que las migraciones requieren un paso explícito. [Guía de actualización de CiviCRM](https://docs.civicrm.org/sysadmin/en/latest/upgrade/drupal8/), [actualización de extensiones](https://docs.civicrm.org/sysadmin/en/latest/customize/extensions/).
- Comprobar bootstrap, login, administración de Drupal, contactos de CiviCRM, envío de un formulario de prueba integrado, SMTP de prueba, archivos persistentes, registros y estado de las migraciones. Verificar Olivero, sus recursos estáticos y, donde esté habilitado, la integración de las reservas de La Clota con CiviCRM. `/healthz` confirma la respuesta de Apache y se complementa con las pruebas funcionales.
- Para Dokploy, acordar ventana, criterios de interrupción y tiempos máximos de recuperación antes de la ejecución. Pausar escrituras y procesos programados, capturar un respaldo coherente y registrar la release anterior. Desplegar el commit probado mediante el flujo de release, repetir las migraciones ensayadas, reconstruir cachés y pasar las pruebas antes de reabrir el tráfico.
- Ante un fallo, mantener las escrituras pausadas. Si los datos siguen siendo compatibles y el esquema está intacto, redesplegar la imagen anterior. Si el esquema o los datos cambiaron, recuperar la release anterior junto con las bases y archivos del mismo punto de restauración. En saltos de MariaDB, ensayar la recuperación sobre almacenamiento separado con la versión anterior del motor. Verificar el servicio recuperado antes de reabrir el tráfico.

## Risks / Trade-offs

- Una actualización dirigida puede mover dependencias compartidas de Drupal y CiviCRM. Revisar el lockfile completo y agrupar únicamente los paquetes que requieran resolverse juntos.
- La comprobación Docker de la CI termina tras compilar. El ensayo funcional con datos restaurados aporta evidencia de migración, persistencia y arranque.
- Cambiar una etiqueta de imagen puede modificar Apache, PHP o el motor incluso con un lockfile idéntico. Registrar los digests y conservar la imagen anterior durante la ventana de recuperación.
