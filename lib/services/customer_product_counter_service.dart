import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/customer_product_counter.dart';

class CustomerProductCounterService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> get _collection {
    return _firestore.collection('customer_product_counters');
  }

  static Future<void> addOrUpdateCounter({
    required String businessId,
    required String customerId,
    required String customerName,
    required String productId,
    required String productName,
    required int targetCount,
    required int addedCount,
  }) async {
    final existing = await _collection
        .where('businessId', isEqualTo: businessId)
        .where('customerId', isEqualTo: customerId)
        .where('productId', isEqualTo: productId)
        .where('isRedeemed', isEqualTo: false)
        .limit(1)
        .get();

    if (existing.docs.isNotEmpty) {
      final oldCounter = CustomerProductCounter.fromJson(
        existing.docs.first.data(),
      );

      final newCount = oldCounter.currentCount + addedCount;

      final updatedCounter = oldCounter.copyWith(
        currentCount: newCount,
        targetCount: targetCount,
        isCompleted: newCount >= targetCount,
        lastUpdatedAt: DateTime.now(),
      );

      await _collection.doc(oldCounter.id).update(
            updatedCounter.toJson(),
          );

      return;
    }

    final newCounter = CustomerProductCounter(
      id: 'CPC-${DateTime.now().millisecondsSinceEpoch}',
      businessId: businessId,
      customerId: customerId,
      customerName: customerName,
      productId: productId,
      productName: productName,
      currentCount: addedCount,
      targetCount: targetCount,
      isCompleted: addedCount >= targetCount,
      isRedeemed: false,
      lastUpdatedAt: DateTime.now(),
      createdAt: DateTime.now(),
    );

    await _collection.doc(newCounter.id).set(
          newCounter.toJson(),
        );
  }

  static Future<void> markAsRedeemed(
    CustomerProductCounter counter,
  ) async {
    final updatedCounter = counter.copyWith(
      isRedeemed: true,
      lastUpdatedAt: DateTime.now(),
    );

    await _collection.doc(counter.id).update(
          updatedCounter.toJson(),
        );
  }

  static Stream<List<CustomerProductCounter>> watchByBusiness(
    String businessId,
  ) {
    return _collection
        .where('businessId', isEqualTo: businessId)
        .snapshots()
        .map((snapshot) {
      final counters = snapshot.docs
          .map((doc) => CustomerProductCounter.fromJson(doc.data()))
          .toList();

      counters.sort((a, b) => b.lastUpdatedAt.compareTo(a.lastUpdatedAt));

      return counters;
    });
  }

  static Stream<List<CustomerProductCounter>> watchByCustomer(
    String customerId,
  ) {
    return _collection
        .where('customerId', isEqualTo: customerId)
        .snapshots()
        .map((snapshot) {
      final counters = snapshot.docs
          .map((doc) => CustomerProductCounter.fromJson(doc.data()))
          .toList();

      counters.sort((a, b) => b.lastUpdatedAt.compareTo(a.lastUpdatedAt));

      return counters;
    });
  }
}