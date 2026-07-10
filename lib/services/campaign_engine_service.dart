import '../models/business.dart';
import '../models/campaign.dart';
import '../models/customer.dart';
import '../models/customer_reward.dart';
import '../models/point_transaction.dart';

import 'campaign_service.dart';
import 'customer_service.dart';
import 'customer_reward_service.dart';
import 'point_transaction_service.dart';

class CampaignEngineService {
  static Future<int> applyCampaignsAfterPurchase({
    required Business business,
    required Customer customer,
    required double amountPaid,
  }) async {
    final campaigns = await CampaignService.getActiveCampaignsOnce(business.id);

    int totalBonusPoints = 0;

    for (final campaign in campaigns) {
      if (!campaign.autoApply || !campaign.isActive) continue;

      if (campaign.campaignType == 'spending') {
        if (amountPaid >= campaign.requiredAmount) {
          if (campaign.rewardType == 'point') {
            final bonusPoints = campaign.rewardValue.round();

            await _giveBonusPoints(
              business: business,
              customer: customer,
              points: bonusPoints,
              note: 'Kampanya: ${campaign.title}',
            );

            totalBonusPoints += bonusPoints;
          } else {
            await _giveCampaignReward(
              business: business,
              customer: customer,
              campaign: campaign,
            );
          }
        }
      }

      if (campaign.campaignType == 'birthday') {
        if (_isBirthdayToday(customer.birthDate) &&
            campaign.rewardType == 'point') {
          final alreadyGiven =
              await PointTransactionService.hasBirthdayBonusThisYear(
                businessId: business.id,
                customerId: customer.id,
              );

          if (alreadyGiven) continue;

          final bonusPoints = campaign.rewardValue.round();

          await _giveBonusPoints(
            business: business,
            customer: customer,
            points: bonusPoints,
            type: 'birthday_bonus',
            note:
                'Doğum günü kampanyası: ${campaign.title} - ${DateTime.now().year}',
          );

          totalBonusPoints += bonusPoints;
        }
      }
    }

    return totalBonusPoints;
  }

  static Future<void> _giveBonusPoints({
    required Business business,
    required Customer customer,
    required int points,
    String type = 'campaign_bonus',
    required String note,
  }) async {
    final updatedCustomer = customer.copyWith(
      totalPoints: customer.totalPoints + points,
    );

    await CustomerService.updateCustomer(updatedCustomer, business.id);

    final transaction = PointTransaction(
      id: 'PT-${DateTime.now().millisecondsSinceEpoch}',
      businessId: business.id,
      businessName: business.name,
      customerId: customer.id,
      customerName: customer.fullName,
      customerPhone: customer.phone,
      amountPaid: 0,
      pointPercent: 0,
      earnedPoints: points,
      type: type,
      note: note,
      createdAt: DateTime.now(),
    );

    await PointTransactionService.addTransaction(transaction);
  }

  static Future<void> _giveCampaignReward({
    required Business business,
    required Customer customer,
    required Campaign campaign,
  }) async {
    final rewardName = campaign.rewardDescription.trim().isEmpty
        ? campaign.title
        : campaign.rewardDescription.trim();

    final reward = CustomerReward(
      id: 'CR-${DateTime.now().millisecondsSinceEpoch}-${campaign.id}',
      businessId: business.id,
      businessName: business.name,
      customerId: customer.id,
      customerName: customer.fullName,
      rewardId: campaign.id,
      rewardName: rewardName,
      rewardType: campaign.rewardType == 'gift'
          ? 'product'
          : campaign.rewardType,
      quantity: campaign.rewardValue.round() <= 0
          ? 1
          : campaign.rewardValue.round(),
      isUsed: false,
      sourceCampaignId: campaign.id,
      sourceCampaignName: campaign.title,
      createdAt: DateTime.now(),
    );

    await CustomerRewardService.addReward(reward);
  }

  static bool _isBirthdayToday(DateTime birthDate) {
    final now = DateTime.now();

    return birthDate.day == now.day && birthDate.month == now.month;
  }
}
