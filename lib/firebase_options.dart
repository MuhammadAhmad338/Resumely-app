// Firebase configuration for project "cvbuildertool-754b3".
//
// Android values come from android/app/google-services.json.
// iOS is not registered in Firebase yet: add an iOS app in the Firebase
// console (bundle ID com.cvbuilder.cvBuilderMobile), or run
// `flutterfire configure`, then fill in [ios] below.
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

class DefaultFirebaseOptions {
  /// Options for the current platform, or null if Firebase isn't set up
  /// for it yet (the app then runs without Firebase).
  static FirebaseOptions? get currentPlatform {
    if (kIsWeb) return null;
    return switch (defaultTargetPlatform) {
      TargetPlatform.android => android,
      TargetPlatform.iOS => ios,
      _ => null,
    };
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC9cswWRVHfvDL0wNmCtFkq55vcVOotE24',
    appId: '1:803691361548:android:41440b73d368b0d73c0529',
    messagingSenderId: '803691361548',
    projectId: 'cvbuildertool-754b3',
    storageBucket: 'cvbuildertool-754b3.firebasestorage.app',
  );

  /// Not configured yet.
  static const FirebaseOptions? ios = null;
}
