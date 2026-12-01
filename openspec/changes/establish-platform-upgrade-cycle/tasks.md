## 1. Establecer el ciclo

- [ ] 1.1 Asignar responsable y fecha de revisión. Incorporar el ciclo mensual y el tratamiento de hotfixes al proceso de releases.
- [ ] 1.2 Registrar release, commit, imágenes y digests de Dokploy, versiones y extensiones activas, bases de Drupal y CiviCRM y almacenamiento persistente.
- [ ] 1.3 Crear staging aislado. Ensayar backup y restauración de la release actual, medir los tiempos y guardar la evidencia de arranque y pruebas funcionales.

## 2. Preparar las primeras propuestas

- [ ] 2.1 Revisar versiones soportadas, avisos y diferencias frente al inventario. Registrar los bloqueos y priorizar el backlog.
- [x] 2.2 Abrir el [primer lote de Drupal, CiviCRM y Webform](../upgrade-drupal-civicrm-stable/design.md) y registrar la resolución y las notas de migración.
- [ ] 2.3 Preparar los lotes siguientes a partir del inventario resultante. Definir los saltos de PHP, Composer y MariaDB en cambios específicos cuando se justifiquen.

## 3. Aplicar el proceso a cada lote

- [ ] 3.1 Actualizar los manifiestos, parches e imágenes que correspondan. Verificar lockfile, release, auditoría y build con los comandos del diseño.
- [ ] 3.2 Ejecutar el ensayo sobre datos restaurados y registrar los comandos exactos, duración, pruebas funcionales y resultado de la recuperación.
- [ ] 3.3 Promover el commit probado por el flujo de release, ejecutar el procedimiento ensayado en Dokploy y registrar la evidencia del periodo de observación.

## 4. Cerrar y volver a revisar

- [ ] 4.1 Registrar las versiones resultantes y el resultado de cada lote aplicado. Archivar cada cambio OpenSpec al completarlo.
- [ ] 4.2 Recalcular candidatos y transitivas desde la release resultante, recoger aplazamientos con sus fechas y fijar la siguiente revisión.
