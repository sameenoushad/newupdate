import 'package:expence_app/HomeAppbar.dart';
import 'package:expence_app/auth/AuthPage.dart';
import 'package:expence_app/components/BalanceCard.dart';
import 'package:expence_app/components/CardList.dart';
import 'package:expence_app/components/FilterRow%20.dart';

import 'package:expence_app/controllars/TransactionControllar.dart';
import 'package:expence_app/pages/AddTransactionPage.dart';

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive/hive.dart';

class HomePage extends StatelessWidget {
  final TransactionController c = Get.put(TransactionController());

  HomePage({super.key});

  // ✅ Logout function (Firebase + Guest clear)
  // ✅ Logout function (Firebase + Guest clear)
  Future<void> _logout(BuildContext context) async {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null && user.isAnonymous) {
      // ✅ Guest logout → clear guest transactions
      final guestBox = await Hive.openBox('guest_transactions');
      await guestBox.clear();

      final userBox = await Hive.openBox('userBox');
      await userBox.clear();
    }

    // ✅ Firebase logout (normal + guest both)
    await FirebaseAuth.instance.signOut();

    // ✅ Back to Login/Signup page (AuthPage)
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (context) => const AuthPage()),
      (route) => false, // sab purane route hata dega
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: HomeAppBar(
        onLogout: () => _logout(context), // 👈 ab ye trigger hoga
      ),

      backgroundColor: Colors.grey[100],
      body: SafeArea(
        child: Column(
          children: [
            
            // ✅ Balance Section
            const SizedBox(height: 10),

            BalanceCard(),
            const SizedBox(height: 10),
            FilterRow(),
            const SizedBox(height: 10),
               Expanded(child: CardList()),
            const SizedBox(height: 10)
        
          ],
        ),
      ),

      // ✅ Add Button
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Get.to(() => AddTransactionPage());
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
