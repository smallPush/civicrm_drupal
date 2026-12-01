## Why

La revisión de la candidata 1.4.0 detectó una contraseña de administrador predeterminada y un control de reinstalación que puede confundir una base poblada con una base vacía.

## What Changes

- Requerir autorización explícita y una contraseña de administrador configurada para crear un sitio.
- Confirmar que la base de destino está vacía antes de iniciar la instalación.
- Añadir comprobaciones de regresión para instalaciones nuevas y arranques de sitios existentes.

## Capabilities

### New Capabilities

- `drupal-bootstrap`: condiciones para instalar Drupal desde el entrypoint y arrancar sitios existentes.

### Modified Capabilities

Ninguna.

## Impact

El primer arranque requiere `DRUPAL_AUTO_INSTALL=1` y `ADMIN_PASSWORD`. Los sitios instalados siguen arrancando sin esos valores.
