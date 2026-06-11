import 'package:flutter/material.dart';

import '../../models/customer.dart';
import '../../models/customer_reward.dart';
import '../../services/customer_reward_service.dart';

class CustomerRewardsScreen extends StatelessWidget {
  final Customer customer;

  const CustomerRewardsScreen({
    super.key,
    required this.customer,
  });

  String rewardIcon(String type) {
    switch (type) {
      case 'product':
        return '🎁';
      case 'discount':
        return '🏷️';
      case 'coupon':
        return '🎟️';
      default:
        return '⭐';
    }
  }

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  Color rewardColor(CustomerReward reward) {
    if (reward.isUsed) return Colors.grey;
    return Colors.deepPurple;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('Ödüllerim'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<CustomerReward>>(
        stream: CustomerRewardService.watchRewardsByCustomer(customer.id),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Text('Ödüller yüklenemedi'),
            );
          }

          if (!snapshot.hasData) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          final rewards = snapshot.data!;
          final activeRewards =
              rewards.where((reward) => !reward.isUsed).toList();
          final usedRewards =
              rewards.where((reward) => reward.isUsed).toList();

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
                    const Icon(
                      Icons.card_giftcard,
                      color: Colors.white,
                      size: 42,
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      'Ödüllerim',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Kazanılmış ve kullanılabilir ödülleriniz',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                'Aktif Ödüller',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              if (activeRewards.isEmpty)
                const Text(
                  'Henüz aktif ödülünüz yok.',
                  style: TextStyle(color: Colors.black54),
                )
              else
                ...activeRewards.map(
                  (reward) => RewardCard(
                    reward: reward,
                    iconText: rewardIcon(reward.rewardType),
                    color: rewardColor(reward),
                    dateText: formatDate(reward.createdAt),
                  ),
                ),

              const SizedBox(height: 26),

              const Text(
                'Kullanılmış Ödüller',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              if (usedRewards.isEmpty)
                const Text(
                  'Henüz kullanılmış ödül yok.',
                  style: TextStyle(color: Colors.black54),
                )
              else
                ...usedRewards.map(
                  (reward) => RewardCard(
                    reward: reward,
                    iconText: rewardIcon(reward.rewardType),
                    color: rewardColor(reward),
                    dateText: reward.usedAt == null
                        ? formatDate(reward.createdAt)
                        : formatDate(reward.usedAt!),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class RewardCard extends StatelessWidget {
  final CustomerReward reward;
  final String iconText;
  final Color color;
  final String dateText;

  const RewardCard({
    super.key,
    required this.reward,
    required this.iconText,
    required this.color,
    required this.dateText,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      child: ListTile(
        contentPadding: const EdgeInsets.all(18),
        leading: CircleAvatar(
          backgroundColor: color,
          child: Text(
            iconText,
            style: const TextStyle(fontSize: 20),
          ),
        ),
        title: Text(
          '${reward.rewardName} x${reward.quantity}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          'İşletme: ${reward.businessName}\n'
          'Kaynak: ${reward.sourceCampaignName.isEmpty ? "-" : reward.sourceCampaignName}\n'
          'Tarih: $dateText\n'
          'Durum: ${reward.isUsed ? "Kullanıldı" : "Aktif"}',
        ),
        trailing: reward.isUsed
            ? const Icon(Icons.check_circle, color: Colors.grey)
            : const Icon(Icons.redeem, color: Colors.deepPurple),
      ),
    );
  }
}