import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/campaign.dart';

class CampaignService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> get _collection {
    return _firestore.collection('campaigns');
  }

  static Future<void> addCampaign(Campaign campaign) async {
    await _collection.doc(campaign.id).set(campaign.toJson());
  }

  static Future<void> updateCampaign(Campaign campaign) async {
    await _collection.doc(campaign.id).update(campaign.toJson());
  }

  static Future<void> deleteCampaign(String campaignId) async {
    await _collection.doc(campaignId).delete();
  }

  static Stream<List<Campaign>> watchCampaignsByBusiness(String businessId) {
    return _collection
        .where('businessId', isEqualTo: businessId)
        .snapshots()
        .map((snapshot) {
      final campaigns = snapshot.docs
          .map((doc) => Campaign.fromJson(doc.data()))
          .toList();

      campaigns.sort((a, b) => b.createdAt.compareTo(a.createdAt));

      return campaigns;
    });
  }

  static Future<List<Campaign>> getActiveCampaignsOnce(
    String businessId,
  ) async {
    final now = DateTime.now();

    final snapshot = await _collection
        .where('businessId', isEqualTo: businessId)
        .where('isActive', isEqualTo: true)
        .get();

    final campaigns = snapshot.docs
        .map((doc) => Campaign.fromJson(doc.data()))
        .where((campaign) {
      return campaign.startDate.isBefore(now) &&
          campaign.endDate.isAfter(now);
    }).toList();

    campaigns.sort((a, b) => b.createdAt.compareTo(a.createdAt));

    return campaigns;
  }
}
