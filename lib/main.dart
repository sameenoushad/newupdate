import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expence_app/CustomBottomNav.dart';
import 'package:expence_app/controllars/NotificationController.dart';
import 'package:expence_app/controllars/TransactionControllar.dart';
import 'package:expence_app/pages/LocalNotificationService.dart';
import 'package:expence_app/pages/NotificationService.dart';
import 'package:expence_app/pages/SplashScreen%20.dart';
import 'package:expence_app/services/FcmService.dart';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get/get.dart';
import 'package:hive_flutter/hive_flutter.dart';

// ✅ Hive wali class alias ke saath import karo
import 'package:expence_app/models/transaction_hive.dart' as hive_model;

@pragma('vm:entry-point')
/// Background notification handler
Future<void> _firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp();
  print("📩 Background message received: ${message.notification?.title}");
  if (message.data.isNotEmpty) {
    print("➡️ Background Data Payload: ${message.data}");
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();

  // 🔹 Background message handler register
  FirebaseMessaging.onBackgroundMessage(_firebaseMessagingBackgroundHandler);
    await dotenv.load(fileName: ".env");

  // 🔹 Hive init
  await Hive.initFlutter();
  Hive.registerAdapter(hive_model.TransactionAdapter());
  await Hive.openBox<hive_model.Transaction>('guest_transactions');
  

  // 🔹 GetX Controllers init
  Get.put(TransactionController());
  Get.put(NotificationController());

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final NotificationService notificationService = NotificationService();

  @override
  void initState() {
    super.initState();

    // 🔹 Permission request
    notificationService.requestPermission(SnackPosition.BOTTOM);

    // 🔹 Firebase init (ab context available hai)
    notificationService.firebaseInit(context);

    // 🔹 Interact message (background/terminated state handle)
    notificationService.Interactmessge(context);

    // 🔹 FCM Service init
    FCMService.firebaseInit();

    // 🔹 Device token print
    notificationService.getDeviceToken().then((token) {
      print("🔥 Device FCM Token: $token");
    });
  }

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: "Expense Tracker",
      debugShowCheckedModeBanner: false,
      home: SplashScreen(),
    );
  }
}
