import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

/// Firebase project of the test app (`--flavor dev`), `thekr-dev-app`.
/// Android only for now. Values come from `firebase apps:sdkconfig`.
class DevFirebaseOptions {
  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyCDKF2PBfKDA9Lg1fDvMFA0_8_CmYk3VnQ',
    appId: '1:1069984036001:android:837c9b040d79963dd36ce0',
    messagingSenderId: '1069984036001',
    projectId: 'thekr-dev-app',
    storageBucket: 'thekr-dev-app.firebasestorage.app',
  );
}
