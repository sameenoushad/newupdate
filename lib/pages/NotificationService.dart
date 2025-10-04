import 'dart:io';
import 'package:expence_app/pages/NotificationPage.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:get/get.dart';
import 'package:app_settings/app_settings.dart';

class NotificationService {
  final FirebaseMessaging _messaging = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _flutterLocalNotificationsPlugin =
      FlutterLocalNotificationsPlugin();

  Future<void> requestPermission(dynamic snackPosition) async {
    NotificationSettings settings = await _messaging.requestPermission(
      alert: true,
      announcement: false,
      badge: true,
      carPlay: false,
      criticalAlert: false,
      provisional: false,
      sound: true,
    );

    if (settings.authorizationStatus == AuthorizationStatus.authorized) {
      print('User granted permission');
    } else if (settings.authorizationStatus ==
        AuthorizationStatus.provisional) {
      print('ℹ User granted provisional permission');
    } else {
      Get.snackbar(
        "Permission Required",
        "Allow notification to get daily expense reminder",
        backgroundColor: Colors.red,
        colorText: Colors.white,
        icon: const Icon(Icons.warning_amber_rounded, color: Colors.white),
        duration: const Duration(seconds: 5),
        margin: const EdgeInsets.all(10),
        snackPosition: snackPosition,
      );

      print(' User declined or has not accepted permission');

      Future.delayed(const Duration(seconds: 2), () {
        AppSettings.openAppSettings(type: AppSettingsType.notification);
      });
    }
  }

  Future<String?> getDeviceToken() async {
    String? token = await _messaging.getToken();
    print(" FCM Token: $token");
    return token;
  }

  void initlocalnotification(
    BuildContext context,
    RemoteMessage message,
  ) async {
    var androidInitialize = const AndroidInitializationSettings(
      '@mipmap/ic_launcher',
    );
    var iOSInitialize = const DarwinInitializationSettings();
    var initializationSettings = InitializationSettings(
      android: androidInitialize,
      iOS: iOSInitialize,
    );

    await _flutterLocalNotificationsPlugin.initialize(
      initializationSettings,
      onDidReceiveNotificationResponse: (response) {
        // TODO: handle tap
      },
    );
  }

  void firebaseInit(BuildContext context) {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      RemoteNotification? notification = message.notification;
      AndroidNotification? android = message.notification?.android;

      if (kDebugMode) {
        print(" New FCM Message Received!");
        print("Title: ${message.notification?.title}");
        print("Body: ${message.notification?.body}");
      }

      if (Platform.isIOS) {
        iosforgroundmessage();
      }

      if (Platform.isAndroid && notification != null && android != null) {
        initlocalnotification(context, message);
        showNotification(notification, android);
      }
    });
  }

  Future<void> showNotification(
    RemoteNotification notification,
    AndroidNotification android,
  ) async {
  
    const AndroidNotificationChannel channel = AndroidNotificationChannel(
      "high_importance_channel",
      "High Importance Notifications",
      importance: Importance.high,
      showBadge: true,
      playSound: true,
    );

    AndroidNotificationDetails androidDetails = AndroidNotificationDetails(
      channel.id,
      channel.name,
      channelDescription: channel.description,
      importance: Importance.high,
      priority: Priority.high,
      playSound: true,
    );

    DarwinNotificationDetails iosDetails = const DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    NotificationDetails notificationDetails = NotificationDetails(
      android: androidDetails,
      iOS: iosDetails,
    );

    Future.delayed(const Duration(milliseconds: 500), () async {
      await _flutterLocalNotificationsPlugin.show(
        0,
        notification.title,
        notification.body,
        notificationDetails,
        payload: 'Default_Sound',
      );
    });
  }

  Future<void> Interactmessge(BuildContext context) async {
    RemoteMessage? initialMessage = await FirebaseMessaging.instance
        .getInitialMessage();

    if (initialMessage != null) {
      handleMessage(context, initialMessage);
    }

    FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
      handleMessage(context, message);
    });
  }

  void handleMessage(BuildContext context, RemoteMessage message) {
    if (message.data['type'] == 'chat') {
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) =>  NotificationPage(),
        ),
      );
    }
  }


  Future<void> iosforgroundmessage() async {
    await FirebaseMessaging.instance
        .setForegroundNotificationPresentationOptions(
          alert: true,
          badge: true,
          sound: true,
        );
  }
}



// import 'package:firebase_messaging/firebase_messaging.dart';
// import 'package:flutter_local_notifications/flutter_local_notifications.dart';

// class NotificationService {
//   final FirebaseMessaging _messaging = FirebaseMessaging.instance;
//   final FlutterLocalNotificationsPlugin _localNotifications =
//       FlutterLocalNotificationsPlugin();

//   Future<void> init() async {
//     // 🔹 Request permission (iOS ke liye mainly)
//     await _messaging.requestPermission(
//       alert: true,
//       badge: true,
//       sound: true,
//     );

//     // 🔹 Android channel setup
//     const AndroidInitializationSettings androidSettings =
//         AndroidInitializationSettings('@mipmap/ic_launcher');

//     const InitializationSettings initSettings =
//         InitializationSettings(android: androidSettings);

//     await _localNotifications.initialize(initSettings);

//     // 🔹 Foreground message listener
//  FirebaseMessaging.onMessage.listen((RemoteMessage message) {
//   print("📩 Foreground Message Received");

//   // 🔹 Notification part (title/body jo console ke notification tab se aati hai)
//   if (message.notification != null) {
//     print("➡️ Notification Title: ${message.notification!.title}");
//     print("➡️ Notification Body: ${message.notification!.body}");

//     _showLocalNotification(
//       message.notification!.title,
//       message.notification!.body,
//     );
//   }

//   // 🔹 Data Payload part (custom key-value jo tum console → custom data me bhejte ho)
//   if (message.data.isNotEmpty) {
//     print("➡️ 🔹 FULL DATA: ${message.data}");

//     // Example custom fields
//     String? amount = message.data['amount'];
//     String? category = message.data['category'];
//     String? transactionId = message.data['transactionId'];

//     print("➡️ Data Payload Title: ${message.data['title']}");
//     print("➡️ Data Payload Body: ${message.data['body']}");
//     print("➡️ Amount: $amount");
//     print("➡️ Category: $category");
//     print("➡️ Transaction ID: $transactionId");
//   }
// });


// // 🔹 Jab user notification click karke app open kare
// FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
//   print("📂 App Opened from Notification");

//   if (message.notification != null) {
//     print("➡️ Notification Title: ${message.notification!.title}");
//     print("➡️ Notification Body: ${message.notification!.body}");
//   }

//   if (message.data.isNotEmpty) {
//     print("➡️ 🔹 FULL DATA: ${message.data}");
//     print("➡️ Title: ${message.data['title']}");
//     print("➡️ Body: ${message.data['body']}");
//     print("➡️ Amount: ${message.data['amount']}");
//     print("➡️ Category: ${message.data['category']}");
//     print("➡️ Transaction ID: ${message.data['transactionId']}");
//   }
// });


//     // 🔹 Token print (terminal me copy paste ke liye)
//     String? token = await _messaging.getToken();
//     print("🔥 FCM Token: $token");
//   }

//   Future<void> _showLocalNotification(String? title, String? body) async {
//     const AndroidNotificationDetails androidDetails =
//         AndroidNotificationDetails(
//       'default_channel',
//       'Default',
//       importance: Importance.max,
//       priority: Priority.high,
//     );

//     const NotificationDetails generalNotificationDetails =
//         NotificationDetails(android: androidDetails);

//     await _localNotifications.show(
//       0,
//       title,
//       body,
//       generalNotificationDetails,
//     );
//   }
// }
