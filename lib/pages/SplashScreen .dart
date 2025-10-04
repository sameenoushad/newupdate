import 'dart:async';

import 'package:expence_app/auth/AuthPage.dart';
import 'package:flutter/material.dart';
import 'package:expence_app/CustomBottomNav.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:hive/hive.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();

 Timer(const Duration(seconds: 3), () async {
  final user = FirebaseAuth.instance.currentUser;
  final box = await Hive.openBox('userBox');
  final isGuest = box.get('isGuest', defaultValue: false);

  if (isGuest == true) {
    // ✅ Guest login → CustomBottomNav
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => CustomBottomNav()),
    );
  } else if (user != null && !user.isAnonymous) {
    // ✅ Normal Firebase user login → CustomBottomNav
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => CustomBottomNav()),
    );
  } else {
    // ✅ Warna AuthPage (login/signup)
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => AuthPage()),
    );
  }
});


  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.deepPurple, Colors.deepPurpleAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // ✅ Wallet Icon inside circular bg
                Container(
                  height: 120,
                  width: 120,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.white.withOpacity(0.2),
                  ),
                  child: const Icon(
                    Icons.account_balance_wallet_rounded,
                    size: 70,
                    color: Colors.white,
                  ),
                ),
                const SizedBox(height: 40),

                // ✅ Welcome Text
                const Text(
                  "Welcome to E-wallet",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),

                // ✅ Subtitle
                const Text(
                  "Simple way to manage money transfer\nand receive quickly.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 50),

                // ✅ Loading indicator (instead of button)
                const CircularProgressIndicator(
                  color: Colors.white,
                )
              ],
            ),
          ),
        ),
      ),
    );
  }
}
