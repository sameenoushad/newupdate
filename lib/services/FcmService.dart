 // ignore: file_names
import 'package:firebase_messaging/firebase_messaging.dart';

class FCMService {
  static void firebaseInit() {
    FirebaseMessaging.onMessage.listen((RemoteMessage message) {
      print("📩 New FCM Message Received!");
      print("Title: ${message.notification?.title}");
      print("Body: ${message.notification?.body}");
    });
  }
}
