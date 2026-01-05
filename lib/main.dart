import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'notification_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  
  await NotificationService.setupFCM();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FCM Demo',
      home: Scaffold(
        appBar: AppBar(title: const Text("FCM Notifications")),
        body: const Center(
          child: Text(
            "FCM is ready.\nCheck Firestore & logs.",
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
