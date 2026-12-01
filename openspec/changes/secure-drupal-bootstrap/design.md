## Context

El entrypoint ejecuta Drush al arrancar. La instalación de Drush puede borrar las tablas de la base seleccionada. El control de arranque anterior solo contaba dos nombres de tabla y suministraba una contraseña de instalación fija.

## Goals / Non-Goals

- Impedir que un fallo de bootstrap dispare una reinstalación sin autorización.
- Preservar el arranque y el perfil de instalación del proyecto.

## Decisions

Consultar el bootstrap primero. Si falla, exigir `DRUPAL_AUTO_INSTALL=1`, una contraseña de al menos 16 caracteres. Bajo un bloqueo exclusivo del volumen de archivos, volver a comprobar el bootstrap y contar las tablas y vistas visibles de la misma conexión que usará el instalador. Cualquier error o resultado distinto de cero detiene el arranque. Liberar el bloqueo y retirar la contraseña del entorno del proceso antes de continuar con Apache.

En Compose, pasar el indicador y la contraseña de instalación desde el entorno. Usar una única instancia instaladora y una base dedicada al aprovisionar. Quitar el indicador y la contraseña tras el primer arranque. Las instancias que comparten el volumen quedan serializadas durante la instalación.

## Risks / Trade-offs

- Una instalación parcial requiere diagnóstico y restauración o aprovisionamiento desde una base nueva antes de volver a instalar.
- El bloqueo coordina instancias que comparten el volumen de archivos. El flujo de instalación usa una sola instancia cuando el almacenamiento no se comparte.
