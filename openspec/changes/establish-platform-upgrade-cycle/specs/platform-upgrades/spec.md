## ADDED Requirements

### Requirement: Inventario y priorización recurrentes

El equipo SHALL revisar mensualmente la release desplegada, dependencias directas y transitivas, imágenes y avisos. Las correcciones urgentes SHALL poder iniciar un ciclo fuera de calendario.

#### Scenario: Revisión ordinaria

- **WHEN** llega la fecha de revisión
- **THEN** se registran versiones desplegadas y candidatas, soporte, compatibilidad, prioridad y fecha de la próxima revisión, aunque no haya actualizaciones aplicables.

#### Scenario: Aviso urgente aplicable

- **WHEN** se confirma un aviso urgente para un componente desplegado
- **THEN** se evalúa de inmediato un lote de corrección mediante la vía de hotfix y se reintegra según el proceso de releases.

### Requirement: Resolución verificable por lote

Cada lote SHALL registrar versiones de origen y destino, paquetes relacionados, efectos en transitivas y parches, y requisitos del entorno.

#### Scenario: Una dependencia bloquea al candidato

- **WHEN** la resolución o el ensayo identifica un prerrequisito incompatible
- **THEN** se define un lote habilitador, se ensaya un lote conjunto si es necesario o se documenta el aplazamiento con fecha de revisión.

### Requirement: Ensayo y recuperación

Cada lote SHALL superar las comprobaciones de CI y las pruebas funcionales en staging. Los lotes con migración SHALL ensayar sus pasos y una restauración compatible antes de desplegar.

#### Scenario: Migración válida en staging

- **WHEN** la imagen candidata arranca sobre una restauración y se aplican los pasos de migración previstos
- **THEN** se verifica que no quedan migraciones previstas pendientes y pasan los flujos funcionales de Drupal, CiviCRM y Webform.

#### Scenario: Falla una comprobación durante el despliegue

- **WHEN** falla una migración o una prueba crítica antes de reabrir el tráfico
- **THEN** se mantienen las escrituras pausadas y se recupera la release anterior, restaurando el conjunto coherente de datos y archivos si hubo cambios incompatibles.

### Requirement: Cierre y reinicio del ciclo

El cierre de un lote SHALL conservar el identificador de la release, las versiones e imágenes resultantes, las evidencias del ensayo y el resultado del despliegue.

#### Scenario: Release verificada

- **WHEN** se verifican el despliegue y el periodo de observación acordado
- **THEN** se archiva el cambio del lote y se actualizan el inventario, las prioridades pendientes y la fecha de la siguiente revisión.
