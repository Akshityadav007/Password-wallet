# Password Wallet

A local Flutter password wallet for Android and other Flutter-supported platforms. Password values are encrypted with libsodium before they are stored in SQLite. The master password is used to derive the vault key with Argon2id. Usernames and entry titles remain visible in the local database in this release.

## Upgrade to version 2

Version 2 keeps the existing Android application ID (`com.example.project_wallet`), SQLite database name (`pw_wallet.db`), schema version, master-password salt, and per-entry encryption format. It does not require a first-launch database rewrite. Install it as an update over the current app; do not uninstall the old app or clear its data.

Android only accepts an in-place update when the APK has the same application ID and signing certificate as the installed app. The release build must therefore use the same release keystore as the installed release. The project configuration currently reads signing values from `android/key.properties`; keep that file and its keystore safe and backed up. If the installed build was signed differently, Android will reject the update and uninstalling first would remove the only on-device database copy.

Keep a separate `.pwbackup` export and its password. The version 2 import flow validates backup integrity and decrypts all entries before replacing the database in one transaction. Restoring a backup replaces the current vault contents.

## Build

From this directory, use Flutter to build the Android release APK:

```sh
flutter pub get
flutter build apk --release
```

The output is `build/app/outputs/flutter-apk/app-release.apk`. Verify that the APK can update the installed app before installing it. Keep the current app and backup until the updated app has opened the vault and several entries have been checked.

## Data and security notes

- SQLite database: `pw_wallet.db`, schema version 3.
- Password values are encrypted at rest; titles, usernames, and basic folder metadata are not encrypted in version 2.
- Android automatic app-data backup is disabled. Use the app's encrypted export for backups.
- Export and restore require the current vault session and the master password associated with the backup.
- Never share the signing keystore, `android/key.properties`, or an unencrypted database copy.

## Development

This is a Flutter application using GetIt for dependency injection, Provider-compatible state classes, SQLite for local persistence, Flutter Secure Storage for authentication metadata, libsodium for cryptography, and `local_auth` for biometric unlock.
