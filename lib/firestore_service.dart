import 'package:cloud_firestore/cloud_firestore.dart' hide Transaction;
import 'transactions.dart';

class FirestoreService {
  static FirebaseFirestore db = FirebaseFirestore.instance;

  // Example method to get data
  static Stream<QuerySnapshot> getData(String collection) {
    return db.collection(collection).snapshots();
  }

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

  // reads online transactions, to be run once at main to sync with global tranasactions    
  static Future<void> loadAllTransactions() async {
      try {
      final querySnapshot = await db.collection("transactions").get();
      Transaction.global_transactions.clear(); // Prevents duplicates on hot restart

      for (var docSnapshot in querySnapshot.docs) {
        Transaction.createEntryFromMap(docSnapshot.data());
        Transaction.global_trans_id = Transaction.global_trans_id + 1;  
      }
      print("Loaded ${Transaction.global_transactions.length} transactions.");
    } catch (e) {
      print("Error loading transactions: $e");
    }
  }

  void testConnection() async {
    try {
      await FirebaseFirestore.instance.collection('test').add({
        'timestamp': FieldValue.serverTimestamp(),
      });
      print('Firebase connection successful');
    } catch (e) {
      print('Firebase connection failed: $e');
    }
  }
  
}