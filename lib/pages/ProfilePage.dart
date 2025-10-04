import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:get/get.dart';
import 'package:hive/hive.dart';
import '../auth/AuthPage.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  Future<void> _logout() async {
    final user = FirebaseAuth.instance.currentUser;

    // Guest check
    final box = await Hive.openBox('userBox');
    final isGuest = box.get('isGuest', defaultValue: false);

    if (isGuest) {
      // ✅ Guest logout → clear hive data
      await box.clear();
      final guestBox = await Hive.openBox('guest_transactions');
      await guestBox.clear();
    }

    // ✅ Firebase logout (guest + normal dono ke liye)
    await FirebaseAuth.instance.signOut();

    // ✅ Go to AuthPage
    Get.offAll(() => const AuthPage());
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder(
      future: Hive.openBox('userBox'),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }

        final box = snapshot.data!;
        final isGuest = box.get('isGuest', defaultValue: false);
        final user = FirebaseAuth.instance.currentUser;

        return Scaffold(
          appBar: AppBar(
            title: const Text("Profile"),
            backgroundColor: Colors.deepPurple,
          ),
          body: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.account_circle,
                    size: 100, color: Colors.deepPurple),
                const SizedBox(height: 20),

                // ✅ User info
                Text(
                  isGuest
                      ? "Guest User"
                      : (user?.email ?? "No Email Found"),
                  style: const TextStyle(
                      fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 40),

                // ✅ Logout button
                ElevatedButton.icon(
                  onPressed: _logout,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 40, vertical: 14),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  icon: const Icon(Icons.logout),
                  label: const Text("Logout"),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
