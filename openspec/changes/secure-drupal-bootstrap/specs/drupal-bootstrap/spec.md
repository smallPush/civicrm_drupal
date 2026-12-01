## ADDED Requirements

### Requirement: Instalación explícita de Drupal

El entrypoint SHALL instalar el sitio solo tras recibir autorización explícita, una contraseña de administrador válida y una comprobación satisfactoria de base vacía.

#### Scenario: Base poblada o consulta no concluyente

- **WHEN** Drupal no arranca y la comprobación devuelve objetos, un error o un resultado ambiguo
- **THEN** el entrypoint finaliza con error y no invoca el instalador.

#### Scenario: Instalación autorizada

- **WHEN** la base está vacía y la instalación se autoriza con una contraseña válida
- **THEN** se instala `civicrm_secure` con las credenciales configuradas.

### Requirement: Arranque de sitios existentes

El entrypoint SHALL arrancar un sitio que completa el bootstrap sin exigir credenciales de instalación.

#### Scenario: Sitio existente

- **WHEN** Drupal completa el bootstrap
- **THEN** el entrypoint aplica los ajustes de arranque y continúa con Apache.
