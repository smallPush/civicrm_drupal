## ADDED Requirements

### Requirement: Revisión asistida con evidencia reproducible

Cada revisión SHALL identificar el SHA y, cuando exista la imagen candidata, su digest. La IA SHALL trabajar con entradas redactadas y citar la evidencia o la comprobación pendiente para cada candidato.

#### Scenario: La configuración efectiva es desconocida

- **WHEN** la IA identifica un riesgo cuya aplicabilidad depende de un módulo, rol o ajuste efectivo
- **THEN** el resultado queda pendiente hasta comprobar esa condición y adjuntar la evidencia.

### Requirement: Verificación antes de promover

La release SHALL contar con una revisión humana de avisos, permisos, secretos e imagen y con pruebas funcionales de seguridad en staging, usando datos y cuentas de prueba.

#### Scenario: Existe un hallazgo grave o una comprobación crítica pendiente

- **WHEN** se propone promover una release con uno de esos resultados
- **THEN** se detiene la promoción hasta resolverlo o documentar una excepción aprobada con mitigación, responsable y vencimiento.

### Requirement: Reevaluación de cambios y avisos

El ciclo SHALL comprobar los controles afectados por cambios en código, dependencia o configuración y reabrir el análisis ante avisos urgentes aplicables.

#### Scenario: Cambia la imagen candidata

- **WHEN** se genera un digest diferente antes de promocionar la release
- **THEN** se vuelve a verificar esa imagen y se adjuntan las nuevas evidencias a la decisión.
