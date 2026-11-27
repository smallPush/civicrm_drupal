# Design

## Context

The Docker build installs from `composer.lock`, applies a local CiviCRM patch, and stages Catalan seed SQL from the release localization archive. The build then copies its root settings templates into `web/sites/default/`, where the checked-in copies have drifted. The existing upgrade rehearsal assumes one named production installation and one shared database.

## Goals

- Deliver the application release first and the portability changes second so each can be verified independently.
- Preserve the existing document root, persistent volume names and mount paths, and static health endpoint.
- Support a fresh installation and a rehearsed upgrade using the same Compose entry point.

## Scope boundaries

MariaDB major-version migration and automation of a live Dokploy rollout are outside this change.

## Decisions

1. **Resolve dependencies under the target PHP runtime.** Target Drupal 11.4.14, CiviCRM 6.20.2, Drush 13.8.1, and Action Provider 1.203. Test PHP 8.5.13 and Composer 2.11.3. Pin the official MariaDB 10.11.19 image since Docker Hub does not yet publish 10.11.20. Update the Drupal and CiviCRM package families together and keep the committed lockfile as the build input. A full unconstrained refresh would widen the dependency changes, so start with a targeted Composer update and its required dependencies.
2. **Keep deployment settings in Compose and canonical PHP templates.** Use the root templates for container builds and any checked-in site entry points. Wire through the CiviCRM base URL and keys. Document a local setup and a production setup that validates the configured URL and requires unique secrets. Use separate Drupal and CiviCRM DSNs with safely encoded credentials and the existing shared-database fallback. Platform-specific environment injection would make it harder to test the same configuration locally.
3. **Ship the matching locale resources with each release.** Select CiviCRM seed data through the documented fresh-install flow, with the upstream default when no locale is selected. Preserve the existing database locale during upgrades. A startup download would tie site availability to the network and the release asset endpoint.
4. **Run migrations explicitly.** Document reusable Compose commands for backup, restore, and upgrade, using the upstream CiviCRM CLI where it supports the required core and extension migrations. The existing queue-based helper is a fallback only if the supported CLI path fails on the rehearsal and the helper is verified against the target release. Explicit execution lets the operator stop between migrations and recover. Site-specific backup and verification records can remain historical references outside the runtime image and generic instructions.

## Risks / Trade-offs

- CiviCRM 6.20.2 restricts PhpSpreadsheet to versions Composer rejects. The approved backport uses the upstream `^5.10` constraint with the 6.20.2 source and removes the superseded spreadsheet patch. Composer needs the revised package metadata before it installs any patches, so a local repository supplies only this package. Keep advisory blocking enabled. Remove the override and source patch when a tagged release includes the dependency update.
- The local `opendir` patch applies to the upstream 6.20.2 source in a dry run. Verify the real Composer build applies it and the resulting container boots.
- Fresh installs and existing installs use different paths. Run both, including a split-database configuration and an HTTPS base URL behind a proxy.
- Production keys may already be injected outside Compose. Inventory their source and carry the values forward when switching to the documented environment variables.
- There is no compatible Docker runtime available in the planning session. Run the build and smoke checks on a Docker-capable host and retain the results before rollout.

## Migration Plan

1. Record the current image and configuration, and back up the database or databases and persisted files. Verify a restore in an isolated Compose project and use the existing keys there.
2. Build from the updated lockfile. On the restored copy, run Drupal database updates, CiviCRM core and extension database upgrades, and cache rebuilds. Check application versions, the static health endpoint, login, contact search, Webform submission, and access to existing records and files.
3. For a live deployment, review the rehearsal results, take a current backup, and run the verified procedure during a maintenance window. Restore the prior image and its matching database, files, and settings if migration fails after changing the schema.
4. Verify the portability changes with a second clean project and rerun the existing-site rehearsal using the canonical settings.
