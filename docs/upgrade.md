# Actualizar Drupal y CiviCRM con Docker Compose

Ensaya el procedimiento en un proyecto Compose independiente con una copia de las bases y los archivos. Usa las claves originales del sitio y una URL de ensayo. Aísla el entorno de los servicios reales de correo, pagos y tareas programadas.

## Copia de seguridad

1. Registra el checkout y la etiqueta o digest de cada imagen desplegada. Conserva las imágenes anteriores y una copia privada de la configuración de entorno, los secretos y los archivos Compose adicionales.
2. Activa el modo de mantenimiento y pausa cron y los procesos externos que escriben en la base. Usa la URL canónica del entorno en los comandos Drush.

   ```bash
   export SITE_URL=https://crm.example.org/
   docker compose exec -Tu www-data web vendor/bin/drush --uri="$SITE_URL" state:set system.maintenance_mode 1 --input-format=integer
   docker compose exec -Tu www-data web vendor/bin/drush --uri="$SITE_URL" cache:rebuild
   ```

3. Guarda los datos en un directorio privado del host. Para una base gestionada, usa una copia consistente del proveedor o un volcado con rutinas, eventos y triggers. Repite la operación para cada base distinta.

   ```bash
   umask 077
   backup_dir=$(mktemp -d)
   docker compose exec -T db sh -ec '
     MYSQL_PWD="$MARIADB_ROOT_PASSWORD" mariadb-dump -u root \
       --single-transaction --routines --events --triggers "$MARIADB_DATABASE"
   ' > "$backup_dir/site.sql"
   docker compose exec -T web tar -C web/sites/default/files -czf - . > "$backup_dir/files.tar.gz"
   (cd "$backup_dir" && sha256sum site.sql files.tar.gz > SHA256SUMS)
   ```

4. Verifica las sumas con `sha256sum -c SHA256SUMS` desde el directorio de la copia y prueba la restauración con la configuración anterior en volúmenes nuevos. Comprueba que los registros y archivos esperados sean accesibles antes de actualizar.

## Migración

Con el sitio en mantenimiento, cambia al checkout de destino y mantén el mismo proyecto y volúmenes. Si también cambia la revisión de MariaDB, confirma que el servicio `db` esté sano con esa revisión. Ejecuta cada paso y comprueba su resultado antes de pasar al siguiente.

```bash
docker compose up -d --build --wait
docker compose exec -Tu www-data web vendor/bin/drush --uri="$SITE_URL" updatedb -y
docker compose exec -Tu www-data web cv --url="$SITE_URL" upgrade:db
docker compose exec -Tu www-data web cv --url="$SITE_URL" upgrade:db --mode=ext
docker compose exec -Tu www-data web vendor/bin/drush --uri="$SITE_URL" cache:rebuild
docker compose exec -Tu www-data web vendor/bin/drush --uri="$SITE_URL" updatedb:status
docker compose exec -Tu www-data web cv --url="$SITE_URL" upgrade:db --dry-run
```

Comprueba las versiones instaladas, la URL de salud, el inicio de sesión, la búsqueda de contactos, un envío de Webform a CiviCRM y el acceso a archivos existentes. Confirma que la versión de base de CiviCRM coincide con la versión del código y que no quedan actualizaciones de extensiones pendientes. Desactiva el mantenimiento con `drush state:set system.maintenance_mode 0 --input-format=integer`, vuelve a reconstruir la caché y reanuda las tareas programadas.

## Recuperación tras un error

Si falla una migración, conserva el sitio en mantenimiento y guarda una copia privada de los registros del fallo. Recupera el checkout, las imágenes y el entorno anteriores. Restaura el volcado y los archivos correspondientes en volúmenes vacíos del proyecto de recuperación. Conserva aparte los volúmenes de la migración fallida hasta confirmar la recuperación.

Con la configuración anterior y los volúmenes vacíos, inicia la base y restaura los datos. Usa el mismo nombre de proyecto de recuperación y el mismo archivo de entorno en todos los comandos.

```bash
docker compose up -d --wait db
docker compose exec -T db sh -ec '
  MYSQL_PWD="$MARIADB_ROOT_PASSWORD" mariadb -u root "$MARIADB_DATABASE"
' < "$backup_dir/site.sql"
docker compose run --rm --no-deps -T web tar -C web/sites/default/files -xzf - < "$backup_dir/files.tar.gz"
docker compose up -d --no-build --wait
```

Para usar imágenes anteriores conservadas con una etiqueta o digest, declara esas referencias en un archivo Compose adicional antes de iniciar los servicios. Restaura también la segunda base si la instalación la usa. Comprueba el estado de ambas aplicaciones y los datos recuperados antes de dirigir el tráfico y reactivar cron.
