import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../models/expense.dart';

class ExpenseViewModel extends ChangeNotifier {
  final FirebaseFirestore firestore = FirebaseFirestore.instance;

  Stream<List<Expense>> get expensesStream {
    return firestore
        .collection('expenses')
        .orderBy('date', descending: true)
        .snapshots()
        .map(
          (snapshot) => snapshot.docs.map((doc) {
            return Expense.fromFirestore(doc.id, doc.data());
          }).toList(),
        );
  }

  Future<String?> addExpense(
    String title,
    double amount,
    String category,
  ) async {
    if (title.trim().isEmpty) {
      return 'Title cannot be empty';
    }

    if (amount <= 0) {
      return 'Amount must be greater than zero';
    }

    try {
      await firestore.collection('expenses').add({
        'title': title.trim(),
        'amount': amount,
        'category': category.trim(),
        'date': Timestamp.fromDate(DateTime.now()),
      });

      return null;
    } catch (e) {
      return 'Failed to add expense: $e';
    }
  }

  Future<String?> editExpense(
    String id,
    String title,
    double amount,
    String category,
  ) async {
    if (title.trim().isEmpty) {
      return 'Title cannot be empty';
    }

    if (amount <= 0) {
      return 'Amount must be greater than zero';
    }

    try {
      await firestore.collection('expenses').doc(id).update({
        'title': title.trim(),
        'amount': amount,
        'category': category.trim(),
      });

      return null;
    } catch (e) {
      return 'Failed to update expense: $e';
    }
  }

  Future<void> deleteExpense(String id) async {
    await firestore.collection('expenses').doc(id).delete();
  }
}