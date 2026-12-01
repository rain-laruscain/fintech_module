import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'transactions.dart';

class FirestoreService {
  static FirebaseFirestore db = FirebaseFirestore.instance;

  // deletes entries
  static Future<void> deleteTransaction(String docId) async {
    await db.collection("transactions").doc(docId).delete().then(
      (doc) => print("Document deleted"),
      onError: (e) => print("Error updating document $e"),
    );
  }

  // adds and edits new entries
  static Future<void> saveTransaction(Map<String, dynamic> data, String docId) async {
    await db.collection("transactions").doc(docId).set(data);
  }

  static Future<void> saveSummary(Map<String, dynamic> data, String docId) async {
    await db.collection("summaries").doc(docId).set(data);
  }

  static Future<void> editExpense(String docId, double expense, double netProfit) async {
    try {
      await db.collection("summaries").doc(docId).set({
        "sum_expenses": expense,
        "sum_net_profit": netProfit,
      }, SetOptions(merge: true));
      print("Summary successfully updated!");
    } catch (e) {
      print("Error updating document: $e");
    }
  }

  // reads online transactions, to be run once at main to sync with global tranasactions    
  static Future<void> loadAllTransAndSums() async {
      try {
      final querySnapshot = await db.collection("summaries").get();
      Summary.global_summaries.clear(); // Prevents duplicates on hot restart
      Transaction.global_transactions.clear(); // Prevents duplicates on hot restart

      for (var docSnapshot in querySnapshot.docs) {
        Summary.createEntryFromMap(docSnapshot.data(), docSnapshot.id);
        Transaction.global_trans_id = Transaction.global_trans_id + 5;  
      }
      print("Loaded ${Transaction.global_transactions.length} transactions.");
    } catch (e) {
      print("Error loading transactions: $e");
    }
  }

  static Future<void> loadSummaryToday(String docIDtoday) async {
    final docRef = await db.collection("summaries").doc(docIDtoday);
    docRef.get().then(
    (DocumentSnapshot docSnapshot) {
      final data = docSnapshot.data() as Map<String, dynamic>;
      Summary.createEntryFromMap(data, docIDtoday);
    },
    onError: (e) => print("Error getting document: $e"),
    );
  }
}