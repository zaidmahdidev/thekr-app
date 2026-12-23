import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart' show appFlavor;
import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:thekr_app/firebase_options.dart';
import 'package:thekr_app/firebase_options_dev.dart';

/// True in the test app (`flutter run/build --flavor dev`).
bool get isDevFlavor => appFlavor == 'dev';

/// The Firebase project this build talks to: the test one for the dev
/// flavor on Android, the real one otherwise.
FirebaseOptions get appFirebaseOptions =>
    isDevFlavor && defaultTargetPlatform == TargetPlatform.android
    ? DevFirebaseOptions.android
    : DefaultFirebaseOptions.currentPlatform;
