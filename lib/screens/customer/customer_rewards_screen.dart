import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../models/business.dart';
import '../../models/customer.dart';
import '../../models/customer_reward.dart';
import '../../models/point_transaction.dart';
import '../../models/reward_item.dart';
import '../../services/customer_reward_service.dart';
import '../../services/reward_item_service.dart';

class CustomerRewardsScreen extends StatelessWidget {
  final Business? business;
  final Customer customer;

  const CustomerRewardsScreen({
    super.key,
    this.business,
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

  String rewardTypeText(String type) {
    switch (type) {
      case 'product':
        return 'Ürün';
      case 'discount':
        return 'İndirim';
      case 'coupon':
        return 'Kupon';
      default:
        return type;
    }
  }

  Future<void> claimReward(
    BuildContext context,
    Business business,
    RewardItem reward,
  ) async {
    if (!reward.isActive) return;

    if (reward.trackStock && reward.stockQuantity <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Bu ödülün stoğu kalmadı')));
      return;
    }

    if (customer.totalPoints < reward.requiredPoints) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bu ödül için bakiyeniz yetersiz')),
      );
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ödülü almak istiyor musunuz?'),
        content: Text(
          '${reward.name} ödülü için ${reward.requiredPoints} TL bakiyeniz kullanılacak.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Ödülü Al'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      final updatedCustomer = customer.copyWith(
        totalPoints: customer.totalPoints - reward.requiredPoints,
      );

      final transaction = PointTransaction(
        id: 'PT-${DateTime.now().millisecondsSinceEpoch}',
        businessId: business.id,
        businessName: business.name,
        customerId: customer.id,
        customerName: customer.fullName,
        customerPhone: customer.phone,
        amountPaid: reward.requiredPoints.toDouble(),
        pointPercent: 0,
        earnedPoints: -reward.requiredPoints,
        type: 'spend',
        note: 'Ödül alımı: ${reward.name}',
        createdAt: DateTime.now(),
      );

      final customerReward = CustomerReward(
        id: 'CR-${DateTime.now().millisecondsSinceEpoch}',
        businessId: business.id,
        businessName: business.name,
        customerId: customer.id,
        customerName: customer.fullName,
        rewardId: reward.id,
        rewardName: reward.name,
        rewardType: reward.rewardType,
        quantity: 1,
        isUsed: false,
        sourceCampaignId: '',
        sourceCampaignName: 'Ödül Kataloğu',
        createdAt: DateTime.now(),
      );

      final batch = FirebaseFirestore.instance.batch();
      final customerData = updatedCustomer.toJson()..['businessId'] = business.id;
      batch.update(
        FirebaseFirestore.instance.collection('customers').doc(customer.id),
        customerData,
      );
      batch.set(
        FirebaseFirestore.instance
            .collection('point_transactions')
            .doc(transaction.id),
        transaction.toJson(),
      );
      batch.set(
        FirebaseFirestore.instance
            .collection('customer_rewards')
            .doc(customerReward.id),
        customerReward.toJson(),
      );
      if (reward.trackStock) {
        batch.update(
          FirebaseFirestore.instance.collection('reward_items').doc(reward.id),
          reward.copyWith(stockQuantity: reward.stockQuantity - 1).toJson(),
        );
      }
      await batch.commit();

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${reward.name} ödülü hesabınıza eklendi')),
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Ödül alınamadı: $e')),
      );
    }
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
            return const Center(child: Text('Ödüller yüklenemedi'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final rewards = snapshot.data!;
          final activeRewards = rewards
              .where((reward) => !reward.isUsed)
              .toList();
          final usedRewards = rewards.where((reward) => reward.isUsed).toList();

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

              if (business != null) ...[
                RewardCatalogSection(
                  business: business!,
                  customer: customer,
                  rewardTypeText: rewardTypeText,
                  onClaim: (reward) => claimReward(context, business!, reward),
                ),
                const SizedBox(height: 26),
              ],

              const Text(
                'Aktif Ödüller',
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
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
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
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

class RewardCatalogSection extends StatelessWidget {
  final Business business;
  final Customer customer;
  final String Function(String type) rewardTypeText;
  final ValueChanged<RewardItem> onClaim;

  const RewardCatalogSection({
    super.key,
    required this.business,
    required this.customer,
    required this.rewardTypeText,
    required this.onClaim,
  });

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<RewardItem>>(
      stream: RewardItemService.watchRewardsByBusiness(business.id),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Card(
            child: Padding(
              padding: EdgeInsets.all(18),
              child: Text('Ödül kataloğu yüklenemedi'),
            ),
          );
        }

        if (!snapshot.hasData) {
          return const Center(child: CircularProgressIndicator());
        }

        final rewards = snapshot.data!
            .where((reward) => reward.isActive)
            .where((reward) => !reward.trackStock || reward.stockQuantity > 0)
            .toList();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Ödül Kataloğu',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Bakiyeniz: ${customer.totalPoints} TL',
              style: const TextStyle(color: Colors.black54),
            ),
            const SizedBox(height: 12),
            if (rewards.isEmpty)
              const Text(
                'Bu işletmede alınabilir ödül yok.',
                style: TextStyle(color: Colors.black54),
              )
            else
              ...rewards.map((reward) {
                final canClaim = customer.totalPoints >= reward.requiredPoints;

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(18),
                    leading: CircleAvatar(
                      backgroundColor: canClaim
                          ? Colors.deepPurple
                          : Colors.grey,
                      child: const Icon(Icons.redeem, color: Colors.white),
                    ),
                    title: Text(
                      reward.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      '${reward.description.isEmpty ? "-" : reward.description}\n'
                      'Tür: ${rewardTypeText(reward.rewardType)}\n'
                      'Gerekli Bakiye: ${reward.requiredPoints} TL'
                      '${reward.trackStock ? "\nStok: ${reward.stockQuantity}" : ""}',
                    ),
                    trailing: ElevatedButton(
                      onPressed: canClaim ? () => onClaim(reward) : null,
                      child: const Text('Al'),
                    ),
                  ),
                );
              }),
          ],
        );
      },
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
          child: Text(iconText, style: const TextStyle(fontSize: 20)),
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
