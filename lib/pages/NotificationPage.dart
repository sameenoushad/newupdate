import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:expence_app/controllars/NotificationController.dart';

class NotificationPage extends StatelessWidget {
  final notifC = Get.find<NotificationController>();

  NotificationPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Notifications"),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
      ),
      body: Obx(() {
        if (notifC.notifications.isEmpty) {
          return const Center(
            child: Text(
              "No notifications yet",
              style: TextStyle(fontSize: 16, color: Colors.grey),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(10),
          itemCount: notifC.notifications.length,
          itemBuilder: (context, index) {
            final n = notifC.notifications[index];
            final DateTime time = n["time"]; // ✅ Ye ab DateTime hoga

            return Card(
  elevation: 4,
  margin: const EdgeInsets.symmetric(vertical: 6),
  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
  child: ListTile(
    leading: CircleAvatar(
      backgroundColor: Colors.deepPurple,
      child: const Icon(Icons.notifications, color: Colors.white),
    ),
    title: Text(
      n["title"],
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
    ),
    subtitle: Text(
      n["message"],
      style: const TextStyle(fontSize: 14, color: Colors.black87),
    ),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          DateFormat('dd MMM, hh:mm a').format(n["time"]),
          style: const TextStyle(fontSize: 12, color: Colors.grey),
        ),
        IconButton(
          icon: const Icon(Icons.delete, color: Colors.red),
          onPressed: () {
            notifC.notifications.removeAt(index);
            Get.snackbar(
              "Deleted",
              "Notification removed",
              snackPosition: SnackPosition.BOTTOM,
              backgroundColor: Colors.red.shade100,
              colorText: Colors.black,
            );
          },
        ),
      ],
    ),
  ),
);

          },
        );
      }),
    );
  }
}
