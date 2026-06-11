import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/customer_reward.dart';

class CustomerRewardService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> get _collection {
    return _firestore.collection('customer_rewards');
  }

  static Future<void> addReward(CustomerReward reward) async {
    await _collection.doc(reward.id).set(reward.toJson());
  }

  static Future<void> markRewardAsUsed(CustomerReward reward) async {
    final updatedReward = reward.copyWith(
      isUsed: true,
      usedAt: DateTime.now(),
    );

    await _collection.doc(reward.id).update(updatedReward.toJson());
  }

  static Stream<List<CustomerReward>> watchRewardsByCustomer(
    String customerId,
  ) {
    return _collection
        .where('customerId', isEqualTo: customerId)
        .snapshots()
        .map((snapshot) {
      final rewards = snapshot.docs
          .map((doc) => CustomerReward.fromJson(doc.data()))
          .toList();

      rewards.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return rewards;
    });
  }

  static Stream<List<CustomerReward>> watchRewardsByBusiness(
    String businessId,
  ) {
    return _collection
        .where('businessId', isEqualTo: businessId)
        .snapshots()
        .map((snapshot) {
      final rewards = snapshot.docs
          .map((doc) => CustomerReward.fromJson(doc.data()))
          .toList();

      rewards.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return rewards;
    });
  }
}