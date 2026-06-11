import 'package:flutter/material.dart';

import '../../models/business.dart';
import '../../models/campaign.dart';
import '../../services/campaign_service.dart';

class CustomerCampaignsScreen extends StatelessWidget {
  final Business business;

  const CustomerCampaignsScreen({
    super.key,
    required this.business,
  });

  String campaignTypeText(String type) {
    switch (type) {
      case 'spending':
        return 'Harcama Kampanyası';
      case 'visit':
        return 'Ziyaret Kampanyası';
      case 'point':
        return 'Puan Kampanyası';
      case 'birthday':
        return 'Doğum Günü Kampanyası';
      default:
        return 'Kampanya';
    }
  }

  String conditionText(Campaign campaign) {
    if (campaign.requiredAmount > 0) {
      return '${campaign.requiredAmount.toStringAsFixed(0)} harcama şartı';
    }

    if (campaign.requiredVisitCount > 0) {
      return '${campaign.requiredVisitCount} ziyaret şartı';
    }

    if (campaign.requiredPoints > 0) {
      return '${campaign.requiredPoints} puan şartı';
    }

    return 'Şartsız kampanya';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('Kampanyalar'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Campaign>>(
        stream: CampaignService.watchCampaignsByBusiness(business.id),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Kampanyalar yüklenemedi'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final now = DateTime.now();

          final campaigns = snapshot.data!
              .where(
                (campaign) =>
                    campaign.isActive &&
                    campaign.startDate.isBefore(now) &&
                    campaign.endDate.isAfter(now),
              )
              .toList();

          return ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Container(
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  color: Colors.deepPurple,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(Icons.campaign, color: Colors.white, size: 42),
                    const SizedBox(height: 14),
                    const Text(
                      'Aktif Kampanyalar',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      business.name,
                      style: const TextStyle(color: Colors.white70),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'İşletmenin aktif kampanyalarını buradan takip edebilirsiniz.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              if (campaigns.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'Şu anda aktif kampanya yok.',
                      style: TextStyle(fontSize: 16, color: Colors.black54),
                    ),
                  ),
                )
              else
                ...campaigns.map(
                  (campaign) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 14),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                const CircleAvatar(
                                  backgroundColor: Colors.deepPurple,
                                  child: Icon(
                                    Icons.campaign,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Text(
                                    campaign.title,
                                    style: const TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 12),

                            Text(
                              campaign.description,
                              style: const TextStyle(color: Colors.black87),
                            ),

                            const SizedBox(height: 14),

                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF0E9FF),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Row(
                                children: [
                                  const Icon(
                                    Icons.card_giftcard,
                                    color: Colors.deepPurple,
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Text(
                                      campaign.rewardDescription.isEmpty
                                          ? 'Ödül tanımı yok'
                                          : campaign.rewardDescription,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            const SizedBox(height: 12),

                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    campaignTypeText(campaign.campaignType),
                                    style: const TextStyle(
                                      color: Colors.black54,
                                    ),
                                  ),
                                ),
                                Text(
                                  conditionText(campaign),
                                  style: const TextStyle(
                                    color: Colors.black54,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}
