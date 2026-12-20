# Android updates

## In-app version check

The Ludus screen checks the latest GitHub Release through the public GitHub Releases API. The **CHECK UPDATES** button can repeat the check manually. If a newer semantic version exists, the game opens the APK asset download URL. Android then asks the user to confirm installation.

This is an Android package update, not an uninstall/reinstall workflow. The package name remains `org.rocketspace.spartacus`; Android preserves app-private save data when the update is signed with the same certificate.

## Publishing a release

1. Build and validate the APK through the Android APK workflow.
2. Create and push a semantic version tag, for example `v0.1.1`.
3. The workflow assigns a monotonically increasing Android `versionCode` from the GitHub Actions run number and uses the tag as `versionName`.
4. The workflow publishes the APK as an asset in the matching GitHub Release.
5. Installed builds compare their version with the latest published release.

Push builds use a `0.0.N` development version so they do not appear newer than stable `0.1.x` releases.

## Signing requirement — not yet solved

Android only installs an APK over an existing app when the signing certificate matches. The current CI workflow creates a fresh debug keystore for each run, so APKs from separate CI runs are **not guaranteed to update over one another**. The updater UI and release lookup do not remove this Android security requirement.

Before distributing update-capable releases, configure one persistent Android signing keystore in GitHub Actions Secrets and use it for every release build. Never commit the keystore or its passwords to the repository. Until persistent signing is configured and tested on a device, treat the update flow as implemented but not yet verified end-to-end.

## Data safety

Do not change `org.rocketspace.spartacus` between releases. Do not clear app data during updates. Keep save data in the app's persistent user-data directory, not in temporary/cache storage.
