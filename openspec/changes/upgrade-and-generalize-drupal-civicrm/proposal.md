# Proposal

## Why

The repository locks Drupal and CiviCRM below available security and maintenance releases. Its Compose configuration also omits several deployment settings and its operational scripts assume a particular Dokploy installation, which makes the base harder to reuse.

## What Changes

- Update Drupal and CiviCRM with their companion packages and refresh related dependencies. Build and verify the resulting lockfile with the target container runtime.
- Document and verify an existing-site upgrade that preserves database records, uploaded files, and CiviCRM keys.
- Make Compose the common deployment entry point, with per-site configuration for URL, secrets, database connections, and locale. Document Dokploy as a Compose deployment example.
- Consolidate the settings templates and remove site-specific operational assumptions from the reusable workflow and runtime image.

## Capabilities

### New Capabilities

- `compose-deployment` provides a configurable Drupal and CiviCRM installation backed by persistent data.
- `stack-upgrade` provides repeatable builds and a verified upgrade path for existing installations.

### Modified Capabilities

## Impact

The change affects Composer manifests, the Docker image, Compose, Drupal and CiviCRM settings, and deployment documentation and helpers. The database stays on the MariaDB 10.11 maintenance series for this release. A MariaDB major-version migration is outside this proposal.
