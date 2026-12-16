import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';

/// Handles Firebase initialization and Firestore offline persistence.
///
/// Setup steps to run once your Firebase project is created:
/// 1. Install the FlutterFire CLI:
///    `dart pub global activate flutterfire_cli`
/// 2. Log in to Firebase:
///    `firebase login`
/// 3. Generate `lib/firebase_options.dart` and Android/iOS config files:
///    `flutterfire configure`
/// 4. Import `firebase_options.dart` here and pass
///    `options: DefaultFirebaseOptions.currentPlatform` to `Firebase.initializeApp`.
abstract final class FirebaseInit {
  static bool _initialized = false;

  static bool get isInitialized => _initialized;

  static Future<void> initialize() async {
    if (_initialized) return;

    try {
      await Firebase.initializeApp(
        // Uncomment after running `flutterfire configure`:
        // options: DefaultFirebaseOptions.currentPlatform,
      );
      FirebaseFirestore.instance.settings = const Settings(
        persistenceEnabled: true,
        cacheSizeBytes: Settings.CACHE_SIZE_UNLIMITED,
      );
      _initialized = true;
    } catch (e) {
      // Allows the app shell and widget tests to run before
      // `flutterfire configure` has been executed.
      debugPrint('Firebase initialization skipped: $e');
      _initialized = false;
    }
  }
}

