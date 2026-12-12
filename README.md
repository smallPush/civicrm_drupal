# Drupal 11 + CiviCRM

Proyecto base para instalar Drupal y CiviCRM con Docker Compose. El servicio `web` utiliza PHP y Apache, sirve `web/` y se construye desde `composer.lock`. El servicio `db` proporciona MariaDB.

## Instalación con Docker Compose

1. Copia `.env.example` a `.env` y configura las credenciales, la URL y las claves del sitio.
2. Ejecuta `docker compose up -d --build --wait`.
3. Comprueba que `http://localhost:8080/healthz` devuelve `ok`. Este endpoint está disponible antes de instalar Drupal.
4. Abre `http://localhost:8080/core/install.php` y completa la instalación de Drupal. También puedes ejecutar `docker compose exec -u www-data web vendor/bin/drush site:install standard --site-name="Drupal + CiviCRM" -y`.
5. Instala CiviCRM en una base de datos nueva con uno de los siguientes comandos. Usa la misma URL que en `CIVICRM_UF_BASEURL`.

   ```bash
   # Idioma predeterminado
   docker compose exec -u www-data web cv --url=http://localhost:8080/ core:install --keep
   # Alternativa para catalán
   docker compose exec -u www-data web cv --url=http://localhost:8080/ core:install --keep --lang=ca_ES
   ```

6. Para habilitar la integración con Webform, ejecuta `docker compose exec -u www-data web vendor/bin/drush en webform_civicrm -y`.

Cada instalación puede usar un nombre de proyecto y un archivo de entorno propios. Asigna un `HOST_PORT` distinto y ajusta la URL de cada una. Usa las mismas opciones en los comandos posteriores para seleccionar sus contenedores y volúmenes.

```bash
docker compose --project-name segundo-sitio --env-file .env.segundo up -d --build --wait
```

## Configuración y persistencia

| Variable | Uso |
| --- | --- |
| `APP_ENV` | Usa `local` para desarrollo y `production` para exigir una URL válida y secretos propios al iniciar `web`. |
| `HOST_PORT` | Puerto publicado en el host. Apache escucha en el puerto 80 dentro del contenedor. |
| `DB_HOST`, `DB_PORT`, `DB_NAME`, `DB_USER`, `DB_PASSWORD` | Conexión de Drupal. El valor predeterminado para el host es el servicio `db`. |
| `DB_ROOT_PASSWORD` | Contraseña de administración del servicio MariaDB. Cámbiala al crear el volumen de producción. |
| `DRUPAL_HASH_SALT` | Sal única para Drupal. Conserva el valor de una instalación existente. |
| `CIVICRM_UF_BASEURL` | URL canónica del sitio, incluida la URL HTTPS pública si hay un proxy. Pasa esta misma URL con `--uri` a Drush y con `--url` a cv. |
| `CIVICRM_SITE_KEY`, `CIVICRM_CRED_KEYS`, `CIVICRM_SIGN_KEYS` | Secretos de CiviCRM. Genera claves nuevas con la [herramienta oficial de CiviCRM](https://docs.civicrm.org/sysadmin/en/latest/setup/secret-keys/) para instalaciones nuevas y conserva las claves de sitios existentes. |
| `CIVICRM_DB_HOST`, `CIVICRM_DB_PORT`, `CIVICRM_DB_NAME`, `CIVICRM_DB_USER`, `CIVICRM_DB_PASSWORD` | Opciones para una base separada. Cada valor omitido se toma de la conexión de Drupal. |
| `CIVICRM_DOMAIN_ID` | Dominio de CiviCRM. El valor predeterminado es 1. Conserva el valor configurado en instalaciones existentes. |

Para separar las bases, crea primero la base y el usuario de CiviCRM, configura sus permisos y asigna las variables `CIVICRM_DB_*`. La conexión de Drupal sigue disponible para la integración con el CMS. Si habilitas vistas o extensiones que consultan ambas bases en una misma sentencia SQL, aprovisiona ambas bases en el mismo servidor y concede los permisos de lectura que requiera esa integración. Si el servidor usa registro binario, verifica con su administrador que la cuenta de CiviCRM pueda crear los triggers que necesita el instalador y el proceso de actualización.

Los archivos públicos y privados se guardan en `drupal_data` y MariaDB almacena sus datos en `db_data`. Conserva los volúmenes y la configuración de entorno cuando recrees los contenedores. Incluye ambas bases en las copias de seguridad si usas conexiones separadas. Los archivos PHP de configuración se gestionan en el repositorio.

## Despliegue con Dokploy

Crea una aplicación de tipo Docker Compose, conecta el repositorio y configura las variables de producción en Dokploy. Asocia el dominio al servicio `web` en el puerto interno 80 y configura `CIVICRM_UF_BASEURL` con la URL HTTPS pública. Al migrar un sitio existente, conserva el proyecto, los volúmenes y los secretos que ya utiliza. Antes de activar `APP_ENV=production`, comprueba que las claves existentes estén disponibles en el entorno del nuevo contenedor.

## Rendimiento

- Apache limita a 12 las solicitudes PHP simultáneas por contenedor. Ajusta ese valor en `docker/apache-prefork.conf` si cambian la memoria disponible o el perfil de carga.
- Las visitas GET/HEAD a `/` sin sesión ni credenciales se redirigen temporalmente al login. Las solicitudes con sesión, cabecera `Authorization` o parámetros de URL conservan el enrutamiento de Drupal.
- Puedes habilitar `dones_performance` después del despliegue para omitir el CSS de CiviCRM solo en el login de Drupal: `docker compose exec -u www-data web vendor/bin/drush en dones_performance -y`. Ejecuta después `drush cr` para regenerar el HTML cacheado. En Dokploy, ejecuta Drush en el contenedor web como `www-data`. Si reviertes a una imagen que no contiene el módulo, desinstálalo primero con `drush pm:uninstall dones_performance -y`.
- Ejecuta la compilación de verificación en GitHub Actions o en un runner externo a producción; programa despliegues y copias intensivas en una ventana de baja carga.

## Actualización y recuperación

Sigue el [procedimiento de actualización y recuperación](docs/upgrade.md). Para preparar una nueva imagen, actualiza los paquetes relacionados en Composer, conserva `composer.json` y `composer.lock` en Git y ejecuta `composer test:docker`.

CiviCRM 6.20.2 usa metadatos locales en `patches/civicrm-core-repository/` para admitir PhpSpreadsheet 5.10 o posterior dentro de la serie 5. El parche correspondiente actualiza el manifiesto instalado y retira el parche de hojas de cálculo anterior. Cuando una versión estable de CiviCRM incorpore este cambio, quita el repositorio local y el parche de `composer.json`, actualiza los tres paquetes de CiviCRM y vuelve a ejecutar `composer audit --locked`.

### Eliminar CiviCRM si no se instaló correctamente

Si la instalación de CiviCRM falla o queda incompleta, primero intenta desactivar los módulos desde Drupal.

En local, ejecuta:

```bash
docker compose exec web ./vendor/bin/drush pm:uninstall -y webform_civicrm civicrm
```

En Dokploy, abre la terminal del contenedor `web` y ejecuta el mismo comando sin `docker compose exec web`:

```bash
./vendor/bin/drush pm:uninstall -y webform_civicrm civicrm
```

Si CiviCRM quedó a medio instalar y el comando anterior falla, haz una copia de seguridad de la base de datos y usa este comando de limpieza desde la terminal del contenedor `web` en Dokploy para quitar los módulos de la configuración activa de Drupal:

```bash
./vendor/bin/drush php:eval '$config = \Drupal::configFactory()->getEditable("core.extension"); foreach (["webform_civicrm", "civicrm"] as $module) { $config->clear("module.$module"); \Drupal::service("keyvalue")->get("system.schema")->delete($module); } $config->save();'
./vendor/bin/drush cr
```

Si también quieres quitar CiviCRM del código del proyecto, elimina los paquetes de Composer y vuelve a construir la imagen localmente:

```bash
composer remove drupal/webform_civicrm civicrm/civicrm-drupal-8 civicrm/civicrm-core civicrm/civicrm-packages civicrm/civicrm-asset-plugin
docker compose up -d --build
```

En Dokploy, no hagas `composer remove` directamente dentro del contenedor para un cambio permanente: el cambio se perderá al redeplegar. Haz el cambio en `composer.json`/`composer.lock`, súbelo al repositorio y redepliega la aplicación.
