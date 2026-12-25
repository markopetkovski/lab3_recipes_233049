import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import '../firebase_options.dart';

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  Stream<RemoteMessage> get onMessage => FirebaseMessaging.onMessage;

  Stream<RemoteMessage> get onMessageOpenedApp =>
      FirebaseMessaging.onMessageOpenedApp;

  Future<RemoteMessage?> getInitialMessage() {
    return _messaging.getInitialMessage();
  }

  Future<bool> isEnabled() async {
    if (!await _messaging.isSupported()) {
      return false;
    }

    final settings = await _messaging.getNotificationSettings();

    return settings.authorizationStatus == AuthorizationStatus.authorized;
  }

  Future<bool> enable() async {
    if (!await _messaging.isSupported()) {
      return false;
    }

    final settings = await _messaging.requestPermission();

    if (settings.authorizationStatus != AuthorizationStatus.authorized) {
      return false;
    }

    await register();

    return true;
  }

  Future<void> register() async {
    _messaging.onRegistered.first.then((id) {
      debugPrint('Firebase Installation ID: $id');
    });

    try {
      await _messaging.register(serviceWorkerScriptPath: _serviceWorkerPath);
    } catch (e) {
      await Future.delayed(const Duration(seconds: 2));
      await _messaging.register(serviceWorkerScriptPath: _serviceWorkerPath);
    }
  }

  String get _serviceWorkerPath {
    final options = DefaultFirebaseOptions.web;

    return Uri(
      path: 'firebase-messaging-sw.js',
      queryParameters: {
        'apiKey': options.apiKey,
        'appId': options.appId,
        'messagingSenderId': options.messagingSenderId,
        'projectId': options.projectId,
      },
    ).toString();
  }
}
