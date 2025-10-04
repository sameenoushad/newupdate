import 'package:expence_app/controllars/TransactionControllar.dart';
import 'package:expence_app/models/Transactionmodels.dart';
import 'package:expence_app/pages/AddTransactionPage.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';

class CardList extends StatelessWidget {
  final TransactionController c = Get.find();

  CardList({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (c.transactions.isEmpty) {
        return const Center(child: Text("No transactions yet"));
      }

      return ListView.builder(
        itemCount: c.transactions.length,
        physics: const BouncingScrollPhysics(), // ✅ scroll enable
        itemBuilder: (context, index) {
          final TransactionModel t = c.transactions[index];

          return Card(
            elevation: 6,
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.all(16),
              title: Text(
                t.title,
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Colors.deepPurple,
                ),
              ),

              // ✅ Note + Date
              subtitle: t.note.isNotEmpty
                  ? Text(
                      "${t.note}\n${t.date.toLocal().toString().split(' ')[0]}",
                      style: GoogleFonts.poppins(
                        fontSize: 14,
                        color: Colors.black87,
                      ),
                    )
                  : null,

              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    "₨ ${t.amount.toStringAsFixed(2)}",
                    style: GoogleFonts.poppins(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: t.amount < 0 ? Colors.red : Colors.green,
                    ),
                  ),
                  const SizedBox(width: 8),

                  // ✏️ Edit
                  IconButton(
                    icon: const Icon(Icons.edit, color: Colors.blue),
                    onPressed: () {
                      Get.to(() => AddTransactionPage(
                            isEdit: true,
                            transaction: t,
                            index: index,
                          ));
                    },
                  ),

                  // 🗑️ Delete
                  IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () => c.deleteTransaction(index),
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }
}
