import 'package:flutter/material.dart';

import '../../models/business.dart';
import '../../models/customer_reward.dart';
import '../../services/customer_reward_service.dart';

class RewardRedemptionScreen extends StatefulWidget {
  final Business business;

  const RewardRedemptionScreen({super.key, required this.business});

  @override
  State<RewardRedemptionScreen> createState() => _RewardRedemptionScreenState();
}

class _RewardRedemptionScreenState extends State<RewardRedemptionScreen> {
  final searchController = TextEditingController();
  String searchText = '';
  bool isSaving = false;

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

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  Future<void> redeemReward(CustomerReward reward) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ödül kullanılsın mı?'),
        content: Text(
          '${reward.customerName} için ${reward.rewardName} ödülü kullanıldı işaretlenecek.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Kullan'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    setState(() => isSaving = true);

    await CustomerRewardService.markRewardAsUsed(reward);

    if (!mounted) return;

    setState(() => isSaving = false);

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('${reward.rewardName} kullanıldı')));
  }

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('Ödül Kullan'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<CustomerReward>>(
        stream: CustomerRewardService.watchRewardsByBusiness(
          widget.business.id,
        ),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Ödüller yüklenemedi'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final activeRewards = snapshot.data!
              .where((reward) => !reward.isUsed)
              .where((reward) {
                if (searchText.isEmpty) return true;
                return reward.customerName.toLowerCase().contains(searchText) ||
                    reward.rewardName.toLowerCase().contains(searchText);
              })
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
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.redeem, color: Colors.white, size: 42),
                    SizedBox(height: 14),
                    Text(
                      'Kasada Ödül Kullan',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Müşterinin kazanılmış ödülünü kullandır ve geçmişe işle.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              TextField(
                controller: searchController,
                decoration: const InputDecoration(
                  labelText: 'Ödül veya müşteri ara',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (value) {
                  setState(() => searchText = value.trim().toLowerCase());
                },
              ),
              const SizedBox(height: 18),
              if (activeRewards.isEmpty)
                const Card(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Text(
                      'Kullanılabilir aktif ödül bulunamadı.',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ),
                )
              else
                ...activeRewards.map(
                  (reward) => Card(
                    margin: const EdgeInsets.only(bottom: 14),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(18),
                      leading: const CircleAvatar(
                        backgroundColor: Colors.deepPurple,
                        child: Icon(Icons.card_giftcard, color: Colors.white),
                      ),
                      title: Text(
                        '${reward.rewardName} x${reward.quantity}',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'Müşteri: ${reward.customerName}\n'
                        'Tür: ${rewardTypeText(reward.rewardType)}\n'
                        'Kaynak: ${reward.sourceCampaignName.isEmpty ? "-" : reward.sourceCampaignName}\n'
                        'Kazanım: ${formatDate(reward.createdAt)}',
                      ),
                      trailing: ElevatedButton(
                        onPressed: isSaving ? null : () => redeemReward(reward),
                        child: const Text('Kullan'),
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
