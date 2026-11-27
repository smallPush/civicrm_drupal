# Tasks

## 1. Release build and upgrade

- [x] 1.1 Update the PHP and Composer build images and the MariaDB 10.11 patch tag. Resolve the target Drupal packages, CiviCRM packages, Drush, and Action Provider under the target PHP runtime. Verify the locked versions with `composer show --locked`, validate the manifests, and run `composer audit --locked`.
- [x] 1.2 Build from a clean checkout with `composer test:docker`. Confirm that the CiviCRM patch applies, the release-matched localization archive is available, installed package versions match the lockfile, and the static health endpoint responds.
- [x] 1.3 Document a Compose-based upgrade and recovery procedure covering backup verification, maintenance mode, Drupal database updates, CiviCRM core and extension database upgrades, cache rebuilds, and restoration of the matching image and data. Exercise the documented commands on an isolated restore and confirm no migrations remain pending.
- [x] 1.4 Smoke test a fresh install and the restored upgrade using the release image. Record the app versions and verify Drupal login, CiviCRM contact search, Webform-to-CiviCRM submission, and access to the restored records and uploaded files.

## 2. Portable deployment configuration

- [x] 2.1 Consolidate the root and site settings, wire the canonical URL and secrets through Compose, and document the local and production environment settings in `.env.example` and the README. Validate Compose rendering, missing or placeholder production secrets, and consistent HTTPS URLs from web and CLI operations.
- [x] 2.2 Use separate Drupal and CiviCRM DSNs where configured, preserve the shared database default, and document the split setup. Verify that CMS integration reaches Drupal with both layouts, including credentials containing URL-reserved characters.
- [x] 2.3 Document how to select the CiviCRM locale at install time. Verify that a default installation and a Catalan installation select their respective seed data and that the locale of a restored site survives upgrade.
- [x] 2.4 Put plain Compose setup first in the README and document Dokploy as an example. Parameterize reusable operational commands, keep site-specific history out of the reusable workflow, and inspect the built image to confirm it excludes historical reports and site-specific scripts.

## 3. Deployment acceptance

- [x] 3.1 Follow the README on a plain Compose host and start two independent projects with different environment files, port assignments, and volumes. Verify `/healthz` before installation, successful installs, isolated data, and persistence after container recreation.
- [x] 3.2 Repeat the existing-site rehearsal and recovery with the portable configuration. Verify database and files volume continuity, preserved keys, and successful CRM and Webform smoke checks after migration.
