## 1. Preparar la revisión de 1.4.0

- [ ] 1.1 Fijar SHA, construir la imagen en CI e identificar el digest, el entorno de staging y el responsable de la decisión.
- [ ] 1.2 Inventariar módulos, extensiones, roles y servicios habilitados. Preparar cuentas, contactos, formularios, reservas y archivos sintéticos.
- [x] 1.3 Preparar las entradas redactadas y revisar localmente el código, los manifiestos y los resultados de herramientas.

## 2. Ejecutar y verificar

- [ ] 2.1 Auditar el lockfile y los avisos oficiales. Resolver la aplicabilidad y disposición de cada uno de los cuatro avisos de PhpSpreadsheet.
- [ ] 2.2 Validar la matriz de roles y acciones, sesiones, formularios y archivos privados con pruebas de comportamiento.
- [ ] 2.3 Verificar la configuración efectiva de secretos, proxy y red. Revisar los permisos y el flujo de publicación de GitHub Actions.
- [ ] 2.4 Generar el inventario de la imagen, revisar avisos del sistema y completar el ensayo de restauración.
- [ ] 2.5 Confirmar, descartar o dejar pendientes los candidatos de la IA y adjuntar una evidencia a cada decisión.

## 3. Decidir y repetir

- [ ] 3.1 Incorporar el informe al lote 1.4.0. Registrar el resultado de promoción y las excepciones con responsable y fecha de vencimiento.
- [ ] 3.2 Incluir la revisión de los controles afectados en los PR pertinentes y la revisión de avisos en el próximo ciclo mensual.

## Evidencia local del 1 de diciembre de 2026

- Auditoría del lockfile realizada. Cuatro avisos en PhpSpreadsheet 5.9.0. El lector ODS se usa en el importador de CiviCRM. Queda por cerrar la aplicabilidad según permisos, lectores y extensiones activos en staging.
- Comprobados el arranque en el código, las variables que Compose pasa al contenedor, las rutas de La Clota con tres perfiles sintéticos y los archivos de protección de directorios privados. La credencial de instalación predeterminada y la comprobación incompleta de base vacía requieren corrección. Quedan pendientes los flujos completos y el contraste con Dokploy.
- Validación de Composer, versiones, sintaxis y ShellCheck superada. El escáner de secretos no detectó coincidencias en el contenido rastreado. El daemon de Docker denegó el build, así que quedan pendientes el digest y el inventario de la imagen.
- El coordinador de Codex Security se detuvo por los permisos de su directorio de resultados. La revisión local se completó de forma independiente y deja pendientes la revisión humana, staging y la decisión de promoción.

## Seguimiento de correcciones

- Los dos hallazgos de arranque están corregidos en [secure-drupal-bootstrap](../secure-drupal-bootstrap/tasks.md) y comprobados con MariaDB local. Falta repetir las comprobaciones con la imagen candidata en staging.
