import 'package:flutter/material.dart';
class TransactionModel {
  String title;
  String note;
  double amount;
  String month;
  DateTime date;
  String type; // Income ya Expense
  bool isEditing;

  TransactionModel({
    required this.title,
    required this.note,
    required this.amount,
    required this.month,
    required this.date,
    required this.type,
    this.isEditing = false,
  });
}


class AppNotification {
  final String title;
  final String message;
  final DateTime time;
  final IconData icon;
  final Color color;

  AppNotification({
    required this.title,
    required this.message,
    required this.time,
    required this.icon,
    required this.color, required String body,
  });
}
