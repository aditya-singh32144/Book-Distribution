import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../firebase/firebase_init.dart';
import '../router/app_router.dart';

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await FirebaseInit.initialize();
}

/// Handles FCM token registration and foreground/background message routing.
class PushNotificationService {
  PushNotificationService(this._ref);

  final Ref _ref;
  StreamSubscription<String>? _tokenSub;
  StreamSubscription<RemoteMessage>? _fgSub;
  StreamSubscription<RemoteMessage>? _openSub;

  Future<void> initialize() async {
    if (!FirebaseInit.isInitialized) return;
    try {
      FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);
      final messaging = FirebaseMessaging.instance;
      await messaging.requestPermission();

      _fgSub?.cancel();
      _fgSub = FirebaseMessaging.onMessage.listen((message) {
        debugPrint('FCM foreground message: ${message.notification?.title}');
      });

      _openSub?.cancel();
      _openSub = FirebaseMessaging.onMessageOpenedApp.listen(_handleNavigation);

      final initial = await messaging.getInitialMessage();
      if (initial != null) {
        _handleNavigation(initial);
      }
    } catch (e) {
      debugPrint('PushNotificationService init skipped: $e');
    }
  }

  Future<void> syncTokenForUser(String uid) async {
    if (!FirebaseInit.isInitialized || uid.isEmpty) return;
    try {
      final messaging = FirebaseMessaging.instance;
      await _tokenSub?.cancel();
      _tokenSub = messaging.onRegistered.listen((newToken) {
        if (newToken.isNotEmpty) {
          _saveToken(uid, newToken);
        }
      });
      await messaging.register();
    } catch (e) {
      debugPrint('FCM token sync skipped: $e');
    }
  }

  Future<void> _saveToken(String uid, String token) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'fcmTokens': FieldValue.arrayUnion([token]),
      });
    } catch (_) {
      // Ignore if user doc does not exist yet during onboarding.
    }
  }

  void _handleNavigation(RemoteMessage message) {
    final route = message.data['route'] as String?;
    final router = _ref.read(appRouterProvider);
    if (route == 'inbox') {
      router.push(AppRoutes.inbox);
    } else if (route == 'reports') {
      router.go(AppRoutes.adminHome);
    }
  }

  void dispose() {
    _tokenSub?.cancel();
    _fgSub?.cancel();
    _openSub?.cancel();
  }
}

final pushNotificationServiceProvider = Provider<PushNotificationService>((ref) {
  final service = PushNotificationService(ref);
  ref.onDispose(service.dispose);
  return service;
});

