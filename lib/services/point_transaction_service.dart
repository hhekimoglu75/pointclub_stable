import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/point_transaction.dart';

class PointTransactionService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> get _collection {
    return _firestore.collection('point_transactions');
  }

  static Future<void> addTransaction(PointTransaction transaction) async {
    await _collection.doc(transaction.id).set(transaction.toJson());
  }

  static Stream<List<PointTransaction>> watchByBusiness(String businessId) {
    return _collection
        .where('businessId', isEqualTo: businessId)
        .snapshots()
        .map((snapshot) {
          final transactions = snapshot.docs
              .map((doc) => PointTransaction.fromJson(doc.data()))
              .toList();

          transactions.sort((a, b) => b.createdAt.compareTo(a.createdAt));

          return transactions;
        });
  }

  static Future<bool> hasBirthdayBonusThisYear({
    required String businessId,
    required String customerId,
  }) async {
    final now = DateTime.now();

    final snapshot = await _collection
        .where('businessId', isEqualTo: businessId)
        .where('customerId', isEqualTo: customerId)
        .where('type', isEqualTo: 'birthday_bonus')
        .get();

    for (final doc in snapshot.docs) {
      final transaction = PointTransaction.fromJson(doc.data());

      if (transaction.createdAt.year == now.year) {
        return true;
      }
    }

    return false;
  }

  static Stream<List<PointTransaction>> watchByCustomer(String customerId) {
    return _collection
        .where('customerId', isEqualTo: customerId)
        .snapshots()
        .map((snapshot) {
          final transactions = snapshot.docs
              .map((doc) => PointTransaction.fromJson(doc.data()))
              .toList();

          transactions.sort((a, b) => b.createdAt.compareTo(a.createdAt));

          return transactions;
        });
  }
}
