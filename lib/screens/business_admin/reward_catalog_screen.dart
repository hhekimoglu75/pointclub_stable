import 'package:flutter/material.dart';

import '../../models/business.dart';
import '../../models/reward_item.dart';
import '../../services/reward_item_service.dart';

class RewardCatalogScreen extends StatelessWidget {
  final Business business;

  const RewardCatalogScreen({
    super.key,
    required this.business,
  });

  void openAddRewardSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => AddRewardSheet(
        business: business,
      ),
    );
  }

  Future<void> deleteReward(
    BuildContext context,
    RewardItem reward,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ödülü silmek istiyor musunuz?'),
        content: Text('${reward.name} silinecek.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text(
              'Sil',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await RewardItemService.deleteReward(reward.id);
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('Ödül Kataloğu'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        onPressed: () => openAddRewardSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Yeni Ödül'),
      ),
      body: StreamBuilder<List<RewardItem>>(
        stream: RewardItemService.watchRewardsByBusiness(
          business.id,
        ),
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
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.card_giftcard,
                      color: Colors.white,
                      size: 42,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      business.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight:
                            FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Kampanyalarda kullanılacak ödüller.',
                      style: TextStyle(
                        color: Colors.white70,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              if (rewards.isEmpty)
                const Text(
                  'Henüz ödül yok. Sağ alttan yeni ödül ekleyin.',
                )
              else
                ...rewards.map(
                  (reward) => Card(
                    margin:
                        const EdgeInsets.only(
                      bottom: 14,
                    ),
                    child: ListTile(
                      contentPadding:
                          const EdgeInsets.all(
                        18,
                      ),
                      leading: CircleAvatar(
                        backgroundColor:
                            reward.isActive
                                ? Colors.green
                                : Colors.grey,
                        child: const Icon(
                          Icons.redeem,
                          color: Colors.white,
                        ),
                      ),
                      title: Text(
                        reward.name,
                        style: const TextStyle(
                          fontWeight:
                              FontWeight.bold,
                        ),
                      ),
                      subtitle: Text(
                        'Tür: ${rewardTypeText(reward.rewardType)}\n'
                        'Puan: ${reward.requiredPoints}\n'
                        'Stok: ${reward.stockQuantity}\n'
                        'Durum: ${reward.isActive ? "Aktif" : "Pasif"}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.delete,
                          color: Colors.red,
                        ),
                        onPressed: () =>
                            deleteReward(
                          context,
                          reward,
                        ),
                      ),
                    ),
                  ),
                ),

              const SizedBox(height: 90),
            ],
          );
        },
      ),
    );
  }
}

class AddRewardSheet extends StatefulWidget {
  final Business business;

  const AddRewardSheet({
    super.key,
    required this.business,
  });

  @override
  State<AddRewardSheet> createState() =>
      _AddRewardSheetState();
}

class _AddRewardSheetState
    extends State<AddRewardSheet> {
  final nameController =
      TextEditingController();

  final descriptionController =
      TextEditingController();

  final valueController =
      TextEditingController();

  final stockController =
      TextEditingController(text: '0');

  final requiredPointsController =
      TextEditingController(text: '0');

  String rewardType = 'product';

  bool isActive = true;
  bool trackStock = false;
  bool isSaving = false;

  Future<void> saveReward() async {
    final name =
        nameController.text.trim();

    final description =
        descriptionController.text.trim();

    final value = double.tryParse(
      valueController.text
          .trim()
          .replaceAll(',', '.'),
    );

    final stock =
        int.tryParse(stockController.text) ??
            0;

    final requiredPoints =
        int.tryParse(
              requiredPointsController.text,
            ) ??
            0;

    if (name.isEmpty ||
        value == null ||
        value <= 0) {
      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Ödül adı ve değer giriniz',
          ),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    final reward = RewardItem(
      id:
          'RW-${DateTime.now().millisecondsSinceEpoch}',
      businessId:
          widget.business.id,
      name: name,
      description: description,
      rewardType: rewardType,
      value: value,
      isActive: isActive,
      trackStock: trackStock,
      stockQuantity: stock,
      requiredPoints:
          requiredPoints,
      createdAt: DateTime.now(),
    );

    await RewardItemService.addReward(
      reward,
    );

    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  void dispose() {
    nameController.dispose();
    descriptionController.dispose();
    valueController.dispose();
    stockController.dispose();
    requiredPointsController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 22,
        right: 22,
        top: 22,
        bottom: MediaQuery.of(context)
                .viewInsets
                .bottom +
            22,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize:
              MainAxisSize.min,
          children: [
            const Text(
              'Yeni Ödül',
              style: TextStyle(
                fontSize: 24,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 18),

            TextField(
              controller:
                  nameController,
              decoration:
                  const InputDecoration(
                labelText:
                    'Ödül Adı',
                hintText:
                    'Kahve, Tatlı, Pizza...',
              ),
            ),

            const SizedBox(height: 14),

            TextField(
              controller:
                  descriptionController,
              decoration:
                  const InputDecoration(
                labelText:
                    'Açıklama',
              ),
            ),

            const SizedBox(height: 14),

            DropdownButtonFormField<
                String>(
              value: rewardType,
              decoration:
                  const InputDecoration(
                labelText:
                    'Ödül Türü',
              ),
              items: const [
                DropdownMenuItem(
                  value: 'product',
                  child:
                      Text('Ürün'),
                ),
                DropdownMenuItem(
                  value: 'discount',
                  child:
                      Text('İndirim'),
                ),
                DropdownMenuItem(
                  value: 'coupon',
                  child:
                      Text('Kupon'),
                ),
              ],
              onChanged: (value) {
                if (value ==
                    null) return;

                setState(() {
                  rewardType =
                      value;
                });
              },
            ),

            const SizedBox(height: 14),

            TextField(
              controller:
                  valueController,
              keyboardType:
                  TextInputType
                      .number,
              decoration:
                  const InputDecoration(
                labelText:
                    'Ödül Değeri',
              ),
            ),

            const SizedBox(height: 14),

            TextField(
              controller:
                  requiredPointsController,
              keyboardType:
                  TextInputType
                      .number,
              decoration:
                  const InputDecoration(
                labelText:
                    'Gerekli Puan',
              ),
            ),

            const SizedBox(height: 14),

            SwitchListTile(
              value:
                  trackStock,
              onChanged:
                  (value) {
                setState(() {
                  trackStock =
                      value;
                });
              },
              title: const Text(
                'Stok Takibi',
              ),
            ),

            if (trackStock)
              TextField(
                controller:
                    stockController,
                keyboardType:
                    TextInputType
                        .number,
                decoration:
                    const InputDecoration(
                  labelText:
                      'Stok',
                ),
              ),

            SwitchListTile(
              value:
                  isActive,
              onChanged:
                  (value) {
                setState(() {
                  isActive =
                      value;
                });
              },
              title: const Text(
                'Aktif',
              ),
            ),

            const SizedBox(height: 18),

            SizedBox(
              width:
                  double.infinity,
              height: 52,
              child:
                  ElevatedButton(
                onPressed:
                    isSaving
                        ? null
                        : saveReward,
                child: Text(
                  isSaving
                      ? 'Kaydediliyor...'
                      : 'Ödülü Kaydet',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}