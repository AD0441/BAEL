# Installation and backups

[Español](INSTALL.md)

Building creates a local development package. To install it explicitly, close Bael and run:

```sh
RELEASE=1 ./script/build_and_run.sh --build-only
python3 script/install_app.py dist/Bael.app /Applications/Bael.app
```

The installer verifies identity and signature, stages a destination copy and restores the previous app if replacement fails. It rejects a destination with another identity and does not close a running Bael session. Write access to Applications may require permission.

Local backups are stored as `Respaldos/Bael-VERSION.zip`, with SHA-256 files and a canonical `Bael.app` archive root. The **two newest versions** are retained; during normal upgrades these are the installed and previous versions. A new build of the same version updates its backup; older versions are removed only after a verified installation. Respaldos is excluded from Git.

To roll back, close Bael, extract the chosen ZIP and use the same installer with that `Bael.app`. These ZIPs contain the application, not projects or keys. Vault backups are created separately in Vault and need their independent recovery key. An ad hoc update may request Keychain authorization to reopen a vault; keep its encrypted backup and recovery key.

The development build is ad hoc signed, without Developer ID or notarization.

## Signing and 0.7 compatibility

`VERSION` and `BUILD_NUMBER` define the package version. `BAEL_SIGNING_IDENTITY` selects an identity already available in Keychain; the default `-` keeps ad hoc signing. Certificates and credentials are not bundled, and the script neither notarizes nor installs on its own. Developer ID signing requires the later checks in [institutional readiness](INSTITUTIONAL_READINESS.en.md).

On the first save of a legacy vault, 0.7 preserves a visible encrypted copy of the old payload beside the chosen file. It uses the same Keychain key and supports rolling back to the earlier app. Earlier apps reject the new version-2 payload. Keep a portable backup and its independent recovery key before updating. Application ZIPs do not replace that backup. See [compatibility and recovery](PROJECT_MANAGEMENT.en.md#compatibility-and-recovery).
