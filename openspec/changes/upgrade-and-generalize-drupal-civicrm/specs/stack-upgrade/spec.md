# Stack Upgrade Spec Delta

## Purpose

Make application releases repeatable and let operators upgrade existing Drupal and CiviCRM installations with a rehearsed recovery path.

## ADDED Requirements

### Requirement: Locked release dependencies
Production builds SHALL install dependencies from the committed lockfile and use matching releases of the Drupal core packages and of the CiviCRM core, Drupal integration, and supporting packages.

#### Scenario: Build from a clean checkout
- **WHEN** the production image is built from the release checkout
- **THEN** the installed package versions match the lockfile
- **AND** CiviCRM has access to release-matched localization resources

### Requirement: Existing-site migration
The upgrade procedure SHALL apply Drupal and CiviCRM core and extension database upgrades while preserving existing configuration, site keys, database records, and uploaded files.

#### Scenario: Upgrade a restored site
- **WHEN** an operator rehearses the upgrade using a restored database and files snapshot with the existing keys
- **THEN** both applications report their target versions and no required database upgrades remain pending
- **AND** Drupal login, CiviCRM contact search, and a configured Webform-to-CiviCRM submission work
- **AND** existing records and uploaded files remain accessible

### Requirement: Recoverable upgrade
The upgrade procedure SHALL document how to verify a pre-upgrade backup, stop after a failed migration, and restore compatible application code and data.

#### Scenario: A database migration fails
- **WHEN** a migration fails after the new image starts applying schema changes
- **THEN** the procedure directs the operator to keep the site out of service until recovery
- **AND** it documents how to restore the matching pre-upgrade database, files, settings, and image
