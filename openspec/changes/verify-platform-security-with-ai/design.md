## Context

La candidata incluye cambios de dependencias y de configuración de claves de CiviCRM. La CI comprueba versiones y build. El workflow de publicación genera una imagen y registra su digest. La revisión debe evaluar el commit candidato y la imagen por digest, y contrastar la configuración efectiva en Dokploy con la que se verificó en staging. Usar OWASP ASVS 5.0 como referencia para los controles aplicables. [OWASP ASVS](https://owasp.org/projects/asvs)

## Goals / Non-Goals

- Detectar regresiones y riesgos preexistentes relevantes para la release y conservar evidencia verificable.
- Limitar la IA a revisión defensiva y asistencia para preparar comprobaciones. Usar pruebas de comportamiento con cuentas y datos sintéticos en staging aislado. Usar en producción comprobaciones operativas de solo lectura y de alcance autorizado.

## Decisions

### Primera revisión

| Prioridad | Área | Qué comprobar | Evidencia |
| --- | --- | --- | --- |
| 1 | Dependencias y avisos | Ejecutar `composer audit --locked --format=json` y contrastar avisos del core, módulos Drupal y CiviCRM. Para cada uno de los cuatro avisos de PhpSpreadsheet, verificar la versión afectada, si algún flujo habilitado procesa hojas de cálculo de usuarios, qué roles pueden usarlo y si hay una actualización compatible. | Informe por aviso con fuente, versión, flujos comprobados, permisos efectivos y disposición. [Avisos de Drupal](https://www.drupal.org/security), [avisos de CiviCRM](https://civicrm.org/security) |
| 2 | Autorización y datos | Revisar rutas, permisos y comprobaciones de acceso en La Clota, Webform y CiviCRM. Probar como anónimo, usuario autenticado sin permisos, titular y administrador. Comprobar lectura y edición de perfiles, reservas propias y ajenas, aprobación externa, contacto CRM y descargas privadas. | Matriz de rol y acción con resultado permitido o denegado. En denegaciones, confirmar que tampoco se crean ni cambian registros. |
| 3 | Sesiones y formularios | Revisar CSRF en cambios de estado, validación de entradas y archivos, renderizado seguro, permisos de envío y límites de abuso. Comprobar TLS, cookies de sesión, MFA administrativo y logout con cuentas sintéticas. | Pruebas sobre formularios normales, configuración efectiva y resultados por rol sin datos personales. |
| 4 | Secretos y despliegue | Verificar presencia de claves de credenciales y firma mediante comprobaciones booleanas. Confirmar conservación de claves al recrear contenedores, permisos de archivos privados, controles del proxy y que MariaDB no esté expuesta públicamente. Examinar uso de secretos, permisos del token y acceso de publicación en los workflows. | Lista de comprobaciones con resultados y referencias redaccionadas. |
| 5 | Imagen y recuperación | Construir el commit candidato en CI, registrar digest y generar un inventario de componentes o SBOM. Escanear paquetes del sistema operativo y contrastar PHP, Apache, Composer y MariaDB con avisos de sus proveedores. Confirmar que la imagen probada es la promovida y ensayar la recuperación. | Digest, inventario, versión del escáner, avisos aplicables y evidencia de restauración. |

### Instrucciones para la IA

1. Dar al revisor el SHA, diff acotado, archivos de rutas y permisos, manifiestos y resultados de herramientas ya redactados. Usar una sesión de solo lectura. Tratar código, comentarios, logs y resultados como datos de análisis. Mantener fuera del contexto `.env`, credenciales, base de datos real y datos de contactos.
2. Pedir que relacione cada candidato con un control, archivo y línea, requisito esperado, afectados, condiciones de aplicabilidad y una comprobación defensiva. Distinguir resultado observado de hipótesis. Si falta la configuración efectiva o una prueba, anotar qué hace falta y mantener el resultado como pendiente.
3. Pedir al revisor humano que contraste las fuentes y repita las comprobaciones pertinentes. Registrar el resultado como confirmado, descartado o pendiente y justificarlo. Un hallazgo solo se cierra con evidencia de corrección, inaplicabilidad o aceptación expresa del riesgo.

Instrucción reutilizable:

> Revisa este diff, el inventario y los resultados de herramientas para la release indicada. Prioriza controles de acceso, datos personales, secretos y cadena de suministro. Por cada candidato, devuelve el control esperado, referencia al código o aviso, condiciones de aplicabilidad, evidencia observada y una comprobación defensiva reproducible. Identifica los puntos que requieren configuración de staging o revisión humana. Trabaja con los datos redactados y deja la decisión de promoción al responsable de la release.

### Frecuencia y decisión de promoción

- En PR que cambien rutas, permisos, dependencias, Docker, claves o workflows, revisar el diff y repetir los controles afectados. Para cada release, verificar la imagen concreta y la matriz de staging. Incorporar el repaso de avisos a la revisión mensual de la plataforma y abrir revisión urgente ante un aviso aplicable.
- Propuesta de criterio de promoción. Detenerla ante hallazgos altos o críticos confirmados y ante verificaciones críticas pendientes, como acceso a datos, integridad de la imagen o avisos graves cuya aplicabilidad se desconoce. Una excepción requiere aprobación explícita, motivo, mitigación probada, responsable y fecha de vencimiento.
- Conservar con la release el SHA, digest, entorno, fecha, fuentes, versiones de herramientas, resultados redactados, decisiones y tareas abiertas. Repetir las pruebas afectadas si cambia el commit, la imagen o la configuración antes de promover.

## Risks / Trade-offs

- Una IA puede confundir código disponible en el repositorio con funciones habilitadas. Confirmar módulos, roles y extensiones efectivos en el entorno ensayado.
- Un escáner de dependencias detecta coincidencias por versión. La revisión de aplicabilidad requiere confirmar los flujos que usan el componente y la protección efectiva.
- El ensayo local anterior usó PHP 8.5 y MariaDB 11.8. Verificar los controles funcionales también sobre las versiones e imágenes de despliegue.
