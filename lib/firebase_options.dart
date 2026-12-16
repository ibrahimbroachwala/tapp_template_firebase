// PLACEHOLDER. Replace this file by running, in the project root:
//
//   dart pub global activate flutterfire_cli
//   flutterfire configure
//
// (see README → Firebase). Until then Firebase is skipped: sign-in and push notifications are off.

import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => throw UnsupportedError(
    'Firebase is not configured. Run `flutterfire configure` to generate lib/firebase_options.dart.',
  );
}
