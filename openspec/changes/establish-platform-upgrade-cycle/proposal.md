## Why

La plataforma fija Drupal 11.4.0-rc2 y CiviCRM 6.15.5 en la release 1.3.0. El proceso de releases ya comprueba la coherencia de versiones y la compilación, pero esas comprobaciones no prueban una migración sobre datos existentes. Hace falta un ciclo que detecte actualizaciones, resuelva sus dependencias y vuelva a evaluar la plataforma desde cada nueva release.

## What Changes

- Proponer una revisión mensual de dependencias directas, transitivas, imágenes y avisos, con una vía inmediata para correcciones urgentes.
- Ejecutar cada actualización en un lote revisable con compatibilidad, pruebas, respaldo, reversión y evidencia de cierre.
- Priorizar la estabilización de Drupal y su integración con Webform y CiviCRM. Evaluar las actualizaciones de runtimes y base de datos en lotes propios cuando sea viable.
- Recalcular el inventario y los candidatos tras cada release o aplazamiento documentado.

## Capabilities

### New Capabilities

- `platform-upgrades`: ciclo repetible para elegir, ensayar, desplegar y verificar actualizaciones de la plataforma.

### Modified Capabilities

Ninguna especificación previa de OpenSpec.

## Impact

Afecta al flujo de releases, a los manifiestos Composer, a los parches y potencialmente a las imágenes de Docker. En Dokploy, la ejecución futura requiere un entorno de ensayo y acceso a los respaldos de las bases y archivos persistentes.
