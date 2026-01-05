import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

// 🔹 Background handler (TOP LEVEL)
Future<void> firebaseBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();

  await FirebaseFirestore.instance.collection('notifications').add({
    'title': message.notification?.title ?? 'No Title',
    'body': message.notification?.body ?? 'No Body',
    'timestamp': DateTime.now(),
  });
}

class NotificationService {
  static final FirebaseMessaging _messaging = FirebaseMessaging.instance;

  // a. Request permission
  static Future<void> requestPermission() async {
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    print('Permission status: ${settings.authorizationStatus}');
  }

  // b. Listen to message events
  static void initializeFCM() async {
    try {
      String? token = await _messaging.getToken();
      print("FCM Token: $token");
    } catch (e) {
      print("FCM token error (emulator safe): $e");
    }

    // App open
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      saveMessageToFirestore(
        message.notification?.title,
        message.notification?.body,
      );
    });

    // Notification tapped
    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      saveMessageToFirestore(
        message.notification?.title,
        message.notification?.body,
      );
    });
  }

  static void initializeBackgroundHandler() {
    FirebaseMessaging.onBackgroundMessage(firebaseBackgroundHandler);
  }

  // c. Save to Firestore
  static Future<void> saveMessageToFirestore(
      String? title, String? body) async {
    await FirebaseFirestore.instance.collection('notifications').add({
      'title': title ?? 'No Title',
      'body': body ?? 'No Body',
      'timestamp': DateTime.now(),
    });
  }

  static Future<void> setupFCM() async {
    await requestPermission();
    initializeBackgroundHandler();
    initializeFCM();
  }
}
