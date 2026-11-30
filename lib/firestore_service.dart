import 'package:cloud_firestore/cloud_firestore.dart';
import 'transactions.dart';

class FirestoreService {
  static FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // Example method to add data
  static Future<void> addData(String collection, Map<String, dynamic> data, ) async {
    await _firestore.collection(collection).add(data);
  }

  // Example method to get data
  static Stream<QuerySnapshot> getData(String collection) {
    return _firestore.collection(collection).snapshots();
  }

  static Future<void> saveTransaction(Map<String, dynamic> data, String docId) async {
    await _firestore.collection('transactions').doc(docId).set(data);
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