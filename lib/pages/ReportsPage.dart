
import 'package:expence_app/models/Transactionmodels.dart';
import 'package:expence_app/pages/AddTransactionPage.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:expence_app/controllars/TransactionControllar.dart';
import 'package:google_fonts/google_fonts.dart';

class ReportsPage extends StatelessWidget {
  final TransactionController c = Get.find();
  final RxString searchQuery = "".obs;

  ReportsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.deepPurple,
        centerTitle: true,
        title: Text("Reports",
            style: GoogleFonts.poppins(
                fontWeight: FontWeight.bold, fontSize: 20, color: Colors.white)),
      ),
      body: Column(
        children: [
          // 🔍 Search bar
          _searchBar(),

          // 📝 Card List
          Expanded(
            child: Obx(() {
              final filtered = c.transactions
                  .where((t) => t.title.toLowerCase().contains(searchQuery.value))
                  .toList();

              if (filtered.isEmpty) {
                return Center(
                    child: Text("No transactions found",
                        style: GoogleFonts.poppins(
                            fontSize: 16, color: Colors.grey[600])));
              }

              return ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: filtered.length,
                itemBuilder: (context, index) {
                  final t = filtered[index];
                  return _transactionCard(t, index);
                },
              );
            }),
          ),
        ],
      ),
    );
  }

  /// 🔍 Search Bar Widget
  Widget _searchBar() => Container(
        padding: const EdgeInsets.all(12.0),
        color: Colors.deepPurple.withOpacity(0.05),
        child: TextField(
          style: GoogleFonts.poppins(fontSize: 14),
          decoration: InputDecoration(
            hintText: "Search transaction...",
            hintStyle: GoogleFonts.poppins(color: Colors.grey[500]),
            prefixIcon: const Icon(Icons.search, color: Colors.deepPurple),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(15),
                borderSide: BorderSide.none),
          ),
          onChanged: (val) => searchQuery.value = val.toLowerCase(),
        ),
      );

  /// 📝 Transaction Card Widget
  Widget _transactionCard(TransactionModel t, int index) => Container(
        margin: const EdgeInsets.symmetric(vertical: 8),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.05),
                blurRadius: 8,
                offset: const Offset(0, 4)),
          ],
        ),
        child: ListTile(
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          title: Text(t.title,
              style: GoogleFonts.poppins(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                  color: Colors.black87)),
          subtitle: Text("${t.date} • ${t.month}",
              style: GoogleFonts.poppins(fontSize: 13, color: Colors.grey[600])),
          leading: CircleAvatar(
            radius: 24,
            backgroundColor: t.amount >= 0 ? Colors.green : Colors.red,
            child: Text(t.amount >= 0 ? "+" : "-",
                style: GoogleFonts.poppins(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold)),
          ),
          trailing: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
          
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

              // 🗑 Delete
              IconButton(
                icon: const Icon(Icons.delete, color: Colors.redAccent),
                onPressed: () {
                  c.deleteTransaction(index);
                  Get.snackbar("Deleted", "Transaction removed",
                      backgroundColor: Colors.red.shade50,
                      colorText: Colors.red);
                },
              ),
            ],
          ),
        ),
      );
}
