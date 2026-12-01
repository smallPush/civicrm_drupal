## 1. Preparar la candidata

- [x] 1.1 Actualizar los grupos de Drupal y CiviCRM, Webform y Drush en Composer.
- [x] 1.2 Revisar el lockfile y registrar los avisos residuales.
- [x] 1.3 Actualizar la versión de proyecto y registrar los destinos de Drupal y CiviCRM.
- [x] 1.4 Pasar las claves de CiviCRM desde el entorno y documentar su conservación.

## 2. Verificar la candidata

- [x] 2.1 Validar los manifiestos, OpenSpec y Compose. Comprobar la instalación y el parche desde el lockfile.
- [ ] 2.2 Construir la imagen con el PHP del Dockerfile.
- [ ] 2.3 Evaluar los avisos de PhpSpreadsheet y documentar su resolución o mitigación antes de promover la release.
- [ ] 2.4 Confirmar el commit desplegado. Ensayar migraciones y restauración en staging con una copia de ese sitio y registrar los resultados.
- [x] 2.5 Ensayar en local con datos sintéticos la migración y el retorno a la release anterior.

## 3. Promover y volver a revisar

- [ ] 3.1 Promover la imagen probada según el proceso de releases y verificar el servicio.
- [ ] 3.2 Registrar el resultado y recalcular los candidatos para el siguiente ciclo.
