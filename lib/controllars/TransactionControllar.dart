import 'package:get/get.dart';
import 'package:expence_app/models/Transactionmodels.dart';

class TransactionController extends GetxController {
  var transactions = <TransactionModel>[].obs;
  var filteredTransactions = <TransactionModel>[].obs;

  var balance = 0.0.obs;
  var totalIncome = 0.0.obs;
  var totalExpense = 0.0.obs;

  var selectedMonth = "".obs;
  var selectedFilter = "Day".obs;

  final months = [
    "January", "February", "March", "April", "May", "June",
    "July", "August", "September", "October", "November", "December",
  ];

  @override
  void onInit() {
    super.onInit();
    applyFilter();
  }

  void addTransaction(TransactionModel t) {
    transactions.add(t);
    _updateTotals(t.amount, add: true);
    selectedMonth.value = t.month;
    applyFilter();
  }

  void deleteTransaction(int i) {
    if (i < 0 || i >= transactions.length) return;
    _updateTotals(transactions[i].amount, add: false);
    transactions.removeAt(i);
    selectedMonth.value =
        transactions.isNotEmpty ? transactions.last.month : "";
    applyFilter();
  }

  void editTransaction(int i, TransactionModel updated) {
    if (i < 0 || i >= transactions.length) return;
    _updateTotals(transactions[i].amount, add: false);
    transactions[i] = updated;
    _updateTotals(updated.amount, add: true);
    selectedMonth.value = updated.month;
    applyFilter();
  }

  void _updateTotals(double amount, {required bool add}) {
    if (add) {
      balance.value += amount;
      if (amount > 0) {
        totalIncome.value += amount;
      } else {
        totalExpense.value += amount.abs();
      }
    } else {
      balance.value -= amount;
      if (amount > 0) {
        totalIncome.value -= amount;
      } else {
        totalExpense.value -= amount.abs();
      }
    }
  }

  void setFilter(String filter) {
    selectedFilter.value = filter;
    applyFilter();
  }

  /// ✅ Apply Day/Week/Month filter
  void applyFilter() {
    DateTime now = DateTime.now();

    filteredTransactions.value = transactions.where((t) {
      if (selectedFilter.value == "Day") {
        return t.date.day == now.day &&
            t.date.month == now.month &&
            t.date.year == now.year;
      } else if (selectedFilter.value == "Week") {
        DateTime start = now.subtract(Duration(days: now.weekday - 1));
        DateTime end = start.add(const Duration(days: 6));
        return t.date.isAfter(start.subtract(const Duration(days: 1))) &&
            t.date.isBefore(end.add(const Duration(days: 1)));
      } else if (selectedFilter.value == "Month") {
        return t.date.month == now.month && t.date.year == now.year;
      }
      return true;
    }).toList();
  }

  /// ✅ Day earning
  double getDayEarning() {
    DateTime now = DateTime.now();
    return transactions
        .where((t) =>
            t.date.day == now.day &&
            t.date.month == now.month &&
            t.date.year == now.year)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  /// ✅ Week earning
  double getWeekEarning() {
    DateTime now = DateTime.now();
    DateTime start = now.subtract(Duration(days: now.weekday - 1));
    DateTime end = start.add(const Duration(days: 6));
    return transactions
        .where((t) =>
            t.date.isAfter(start.subtract(const Duration(days: 1))) &&
            t.date.isBefore(end.add(const Duration(days: 1))))
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  /// ✅ Month earning
  double getMonthEarning() {
    DateTime now = DateTime.now();
    return transactions
        .where((t) => t.date.month == now.month && t.date.year == now.year)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  getTodayEarning() {}
}
