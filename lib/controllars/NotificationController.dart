import 'package:flutter/material.dart';
import 'package:get/get.dart';

class NotificationController extends GetxController {
  var notifications = <Map<String, dynamic>>[].obs;
  var filter = "day".obs; // default = day

  void addNotification(String title, String message,
      {IconData? icon, Color? color}) {
    String period = _getPeriod(DateTime.now());

    notifications.insert(0, {
      "title": title,
      "message": message,
      "time": DateTime.now(),
      "period": period, // ✅ yahan day/week/month save ho raha
      "icon": icon ?? Icons.notifications,
      "color": color ?? Colors.deepPurple,
    });
  }

  // ✅ Period detect
  String _getPeriod(DateTime date) {
    final now = DateTime.now();

    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return "day";
    } else if (date.isAfter(now.subtract(const Duration(days: 7)))) {
      return "week";
    } else if (date.year == now.year && date.month == now.month) {
      return "month";
    }
    return "other";
  }

  // ✅ Filtered notifications
  List<Map<String, dynamic>> get filteredNotifications {
    return notifications.where((n) => n["period"] == filter.value).toList();
  }
}
