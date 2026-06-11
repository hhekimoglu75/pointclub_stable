import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/reward_item.dart';

class RewardItemService {
  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>>
      get _collection {
    return _firestore.collection('reward_items');
  }

  static Future<void> addReward(
    RewardItem reward,
  ) async {
    await _collection.doc(reward.id).set(
          reward.toJson(),
        );
  }

  static Future<void> updateReward(
    RewardItem reward,
  ) async {
    await _collection.doc(reward.id).update(
          reward.toJson(),
        );
  }

  static Future<void> deleteReward(
    String rewardId,
  ) async {
    await _collection.doc(rewardId).delete();
  }

  static Stream<List<RewardItem>>
      watchRewardsByBusiness(
    String businessId,
  ) {
    return _collection
        .where(
          'businessId',
          isEqualTo: businessId,
        )
        .snapshots()
        .map(
      (snapshot) {
        final rewards = snapshot.docs
            .map(
              (doc) =>
                  RewardItem.fromJson(
                doc.data(),
              ),
            )
            .toList();

        rewards.sort(
          (a, b) =>
              a.name.compareTo(
            b.name,
          ),
        );

        return rewards;
      },
    );
  }

  static Future<List<RewardItem>>
      getRewardsOnce(
    String businessId,
  ) async {
    final snapshot = await _collection
        .where(
          'businessId',
          isEqualTo: businessId,
        )
        .get();

    final rewards = snapshot.docs
        .map(
          (doc) =>
              RewardItem.fromJson(
            doc.data(),
          ),
        )
        .toList();

    rewards.sort(
      (a, b) =>
          a.name.compareTo(
        b.name,
      ),
    );

    return rewards;
  }
}