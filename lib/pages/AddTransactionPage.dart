import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:expence_app/controllars/TransactionControllar.dart';
import 'package:expence_app/controllars/NotificationController.dart';
import 'package:expence_app/models/Transactionmodels.dart';

class AddTransactionPage extends StatelessWidget {
  final c = Get.find<TransactionController>();
  final notifC = Get.find<NotificationController>();

  final titleController = TextEditingController();
  final noteController = TextEditingController();
  final amountController = TextEditingController();

  final RxString selectedMonth = "January".obs;
  final RxBool isIncome = true.obs;

  final bool isEdit;
  final TransactionModel? transaction;
  final int? index;

  final months = const [
    "January","February","March","April","May","June",
    "July","August","September","October","November","December"
  ];

  AddTransactionPage({super.key, this.isEdit = false, this.transaction, this.index}) {
    if (isEdit && transaction != null) {
      titleController.text = transaction!.title;
      noteController.text = transaction!.note;
      amountController.text = transaction!.amount.abs().toString();
      selectedMonth.value = transaction!.month;
      isIncome.value = transaction!.amount >= 0;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        title: Text(isEdit ? "Edit Transaction" : "Add Transaction"),
        centerTitle: true,
        backgroundColor: Colors.deepPurple,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _buildTextField(titleController, "Title", Icons.title),
            _gap(),
            _buildTextField(noteController, "Note", Icons.note),
            _gap(),

            // Month Dropdown
            Obx(() => DropdownButtonFormField(
              value: selectedMonth.value,
              decoration: _inputDecoration("Select Month", Icons.calendar_month),
              items: months.map((m) => DropdownMenuItem(value: m, child: Text(m))).toList(),
              onChanged: (val) => selectedMonth.value = val!,
            )),
            _gap(),

            // Income / Expense Toggle
            Obx(() => Row(
              children: [
                _toggleButton("Income", Icons.arrow_downward, isIncome.value, () => isIncome.value = true, Colors.green),
                const SizedBox(width: 12),
                _toggleButton("Expense", Icons.arrow_upward, !isIncome.value, () => isIncome.value = false, Colors.red),
              ],
            )),
            _gap(),

            _buildTextField(amountController, "Amount", Icons.currency_rupee, keyboard: TextInputType.number),
            _gap(),

            // Save Button
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: _saveTransaction,
                child: Text(isEdit ? "Update Transaction" : "Save Transaction",
                    style: const TextStyle(fontSize: 18, color: Colors.white)),
              ),
            )
          ],
        ),
      ),
    );
  }

  /// ================= Helper Functions =================
  void _saveTransaction() {
  final title = titleController.text.trim();
  final note = noteController.text.trim();
  final amount = double.tryParse(amountController.text.trim()) ?? 0;

  if (title.isEmpty || amount == 0) {
    Get.snackbar(
      "Error",
      "Please fill all fields properly",
      snackPosition: SnackPosition.BOTTOM,
      backgroundColor: Colors.red[100],
      colorText: Colors.black,
    );
    return;
  }

  final finalAmount = isIncome.value ? amount : -amount;

  if (isEdit && index != null && transaction != null) {
    // ✅ Update transaction
    final updated = TransactionModel(
      title: title,
      amount: finalAmount,
      date: transaction!.date,
      note: note,
      month: selectedMonth.value,
      type: isIncome.value ? "Income" : "Expense",
    );
    c.editTransaction(index!, updated);

    Get.back();
    Get.snackbar(
      "Updated",
      "Transaction updated successfully",
      backgroundColor: Colors.green[100],
      colorText: Colors.black,
    );
  } else {
    // ✅ New transaction
    c.addTransaction(TransactionModel(
      title: title,
      amount: finalAmount,
      date: DateTime.now(),
      note: note,
      month: selectedMonth.value,
      type: isIncome.value ? "Income" : "Expense",
    ));

    // ✅ Sirf expense par notification
    if (!isIncome.value) {
      notifC.addNotification(
        "Expense Added",
        "You spent Rs. ${finalAmount.abs()} | Balance: Rs. ${c.balance.value}",
        icon: Icons.money_off,
        color: Colors.red,
      );
    }

    Get.back();
    Get.snackbar(
      "Success",
      "Transaction added successfully",
      backgroundColor: Colors.green[100],
      colorText: Colors.black,
    );
  }
}
}
  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {TextInputType keyboard = TextInputType.text}) {
    return TextField(
      controller: controller,
      keyboardType: keyboard,
      decoration: _inputDecoration(label, icon),
    );
  }

  InputDecoration _inputDecoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: Colors.deepPurple),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
      contentPadding: const EdgeInsets.symmetric(vertical: 18, horizontal: 16),
    );
  }

  Widget _gap() => const SizedBox(height: 16);

  Widget _toggleButton(String text, IconData icon, bool isSelected, VoidCallback onTap, Color color) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          height: 50,
          decoration: BoxDecoration(
            color: isSelected ? color.withOpacity(0.2) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: isSelected ? color : Colors.grey.shade300, width: 2),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: isSelected ? color : Colors.grey),
              const SizedBox(width: 8),
              Text(text, style: TextStyle(color: isSelected ? color : Colors.grey, fontWeight: FontWeight.w600)),
            ],
          ),
        ),
      ),
    );
  }
