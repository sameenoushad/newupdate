import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:hive/hive.dart';

//  Sirf Hive wali Transaction class ke liye
import 'package:expence_app/models/transaction_hive.dart' as hive_model;

class DataService {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  final guestBox = Hive.box<hive_model.Transaction>('guest_transactions');

  bool get isGuest {
    final user = _auth.currentUser;
    return user != null && user.isAnonymous;
  }

  Future<void> addTransaction(String title, double amount) async {
    final user = _auth.currentUser;
    if (isGuest) {
      guestBox.add(hive_model.Transaction(
        title: title,
        amount: amount,
        date: DateTime.now(), category: '',
      ));
    } else {
      await _firestore
          .collection('users')
          .doc(user!.uid)
          .collection('transactions')
          .add({
        'title': title,
        'amount': amount,
        'date': DateTime.now(),
      });
    }
  }

  List<hive_model.Transaction> getGuestTransactions() {
    return guestBox.values.toList();
  }

  Stream<QuerySnapshot<Map<String, dynamic>>> getNormalTransactions() {
    final user = _auth.currentUser;
    return _firestore
        .collection('users')
        .doc(user!.uid)
        .collection('transactions')
        .orderBy('date', descending: true)
        .snapshots();
  }
}
