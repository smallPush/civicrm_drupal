# Compose Deployment Spec Delta

## Purpose

Deploy the same Drupal and CiviCRM stack across independent Compose projects using per-site configuration and persistent storage.

## ADDED Requirements

### Requirement: Independent Compose installations
The stack SHALL support independent installations using Compose project names, environment files, and persistent volumes.

#### Scenario: Start a second site
- **WHEN** a second Compose project starts with unique credentials, a different host port, and fresh volumes
- **THEN** it can install Drupal and CiviCRM independently of the first site
- **AND** its database and uploaded files are stored in its own volumes

#### Scenario: Recreate the web service
- **WHEN** Compose recreates the web container with the existing volumes and environment
- **THEN** the installed site, uploads, and runtime settings remain available

### Requirement: Per-site URL and secrets
The web service SHALL receive the site URL and deployment secrets from its configuration. Production setup SHALL require deployer-provided secrets.

#### Scenario: Run behind an HTTPS proxy
- **WHEN** a deployment supplies its canonical HTTPS URL, Drupal hash salt, and CiviCRM site, credential, and signing keys
- **THEN** web and CLI operations use the configured site URL and keys
- **AND** CiviCRM generates public links using the canonical HTTPS URL

#### Scenario: Missing production secrets
- **WHEN** a production deployment lacks a required secret or supplies a documented placeholder
- **THEN** configuration fails with an error that identifies the missing or invalid variable without exposing its value

### Requirement: Shared and separate database connections
CiviCRM SHALL use the Drupal database by default and support an explicit separate CiviCRM database while retaining access to the Drupal database for CMS integration.

#### Scenario: Shared MariaDB service
- **WHEN** a deployment supplies only the Drupal database settings
- **THEN** Drupal and CiviCRM use the configured shared database

#### Scenario: Separate CiviCRM database
- **WHEN** a deployment supplies a distinct CiviCRM database connection
- **THEN** CiviCRM uses it for CRM data and the Drupal connection for CMS integration
- **AND** credentials with URL-reserved characters work in both connections

### Requirement: Deployment-specific locale
Fresh installations SHALL support a chosen CiviCRM locale with matching bundled localization files where available.

#### Scenario: Install two sites with different locales
- **WHEN** one deployment selects Catalan and another uses the default locale
- **THEN** the Catalan deployment can use the Catalan seed data and the default deployment uses the upstream default

### Requirement: Platform-independent deployment
The documented Compose workflow SHALL run without site-specific identifiers or Dokploy internals, and the runtime image SHALL exclude site-specific operational scripts and records.

#### Scenario: Plain Compose startup
- **WHEN** an operator follows the base instructions on a Compose host with no Dokploy installation
- **THEN** the web and database services start and the static health endpoint responds before Drupal is installed
