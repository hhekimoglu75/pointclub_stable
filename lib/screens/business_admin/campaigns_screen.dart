import 'package:flutter/material.dart';
import '../../models/business.dart';
import '../../models/campaign.dart';
import '../../services/campaign_service.dart';

class CampaignsScreen extends StatelessWidget {
  final Business business;

  const CampaignsScreen({super.key, required this.business});

  String campaignTypeText(String type) {
    switch (type) {
      case 'spending':
        return 'Harcama';
      case 'visit':
        return 'Ziyaret';
      case 'point':
        return 'Puan';
      case 'birthday':
        return 'Doğum Günü';
      case 'manual':
        return 'Manuel';
      default:
        return type;
    }
  }

  String rewardValueText(Campaign campaign) {
    if (campaign.rewardType == 'point') {
      return '${campaign.rewardValue.toStringAsFixed(0)} TL';
    }

    if (campaign.rewardType == 'discount') {
      return '%${campaign.rewardValue.toStringAsFixed(0)}';
    }

    return campaign.rewardValue.toStringAsFixed(0);
  }

  String rewardTypeText(String type) {
    switch (type) {
      case 'point':
        return 'Ekstra Puan';
      case 'gift':
        return 'Hediye';
      case 'discount':
        return 'İndirim';
      default:
        return type;
    }
  }

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  void openAddCampaignSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => AddCampaignSheet(business: business),
    );
  }

  Future<void> deleteCampaign(BuildContext context, Campaign campaign) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kampanyayı silmek istiyor musunuz?'),
        content: Text('${campaign.title} silinecek.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Vazgeç'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sil', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    await CampaignService.deleteCampaign(campaign.id);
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
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        onPressed: () => openAddCampaignSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Yeni Kampanya'),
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

          final campaigns = snapshot.data!;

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
                    Text(
                      business.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Harcama, ziyaret, puan veya hediye kampanyaları oluştur.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              if (campaigns.isEmpty)
                const Text(
                  'Henüz kampanya yok. Sağ alttan yeni kampanya ekleyin.',
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                )
              else
                ...campaigns.map((campaign) {
                  final isExpired = campaign.endDate.isBefore(DateTime.now());

                  return Card(
                    margin: const EdgeInsets.only(bottom: 14),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(18),
                      leading: CircleAvatar(
                        backgroundColor: !campaign.isActive || isExpired
                            ? Colors.grey
                            : Colors.deepPurple,
                        child: const Icon(
                          Icons.local_offer,
                          color: Colors.white,
                        ),
                      ),
                      title: Text(
                        campaign.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        '${campaign.description}\n'
                        'Tür: ${campaignTypeText(campaign.campaignType)}\n'
                        'Ödül: ${rewardTypeText(campaign.rewardType)} - ${rewardValueText(campaign)} - ${campaign.rewardDescription}\n'
                        'Tarih: ${formatDate(campaign.startDate)} - ${formatDate(campaign.endDate)}\n'
                        'Durum: ${campaign.isActive ? "Aktif" : "Pasif"}'
                        '${isExpired ? " / Süresi Doldu" : ""}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => deleteCampaign(context, campaign),
                      ),
                    ),
                  );
                }),

              const SizedBox(height: 90),
            ],
          );
        },
      ),
    );
  }
}

class AddCampaignSheet extends StatefulWidget {
  final Business business;

  const AddCampaignSheet({super.key, required this.business});

  @override
  State<AddCampaignSheet> createState() => _AddCampaignSheetState();
}

class _AddCampaignSheetState extends State<AddCampaignSheet> {
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();
  final rewardValueController = TextEditingController();
  final rewardDescriptionController = TextEditingController();
  final requiredAmountController = TextEditingController(text: '0');
  final requiredVisitCountController = TextEditingController(text: '0');
  final requiredPointsController = TextEditingController(text: '0');
  final emailSubjectController = TextEditingController();
  final emailBodyController = TextEditingController();

  String campaignType = 'spending';
  String rewardType = 'point';

  bool requireConsecutiveDays = false;
  bool isActive = true;
  bool autoApply = true;
  bool isSaving = false;

  DateTime startDate = DateTime.now();
  DateTime endDate = DateTime.now().add(const Duration(days: 30));

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  Future<void> selectStartDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: startDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
    );

    if (selected != null) {
      setState(() {
        startDate = selected;
        if (endDate.isBefore(startDate)) {
          endDate = startDate.add(const Duration(days: 30));
        }
      });
    }
  }

  Future<void> selectEndDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: endDate,
      firstDate: startDate,
      lastDate: DateTime(2100),
    );

    if (selected != null) {
      setState(() {
        endDate = selected;
      });
    }
  }

  Future<void> saveCampaign() async {
    final title = titleController.text.trim();
    final description = descriptionController.text.trim();
    final rewardDescription = rewardDescriptionController.text.trim();
    final emailSubject = emailSubjectController.text.trim();
    final emailBody = emailBodyController.text.trim();

    final rewardValue = double.tryParse(
      rewardValueController.text.trim().replaceAll(',', '.'),
    );

    final requiredAmount =
        double.tryParse(
          requiredAmountController.text.trim().replaceAll(',', '.'),
        ) ??
        0;

    final requiredVisitCount =
        int.tryParse(requiredVisitCountController.text.trim()) ?? 0;

    final requiredPoints =
        int.tryParse(requiredPointsController.text.trim()) ?? 0;

    if (title.isEmpty ||
        description.isEmpty ||
        rewardDescription.isEmpty ||
        rewardValue == null ||
        rewardValue <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Başlık, açıklama ve ödül bilgilerini doldurun'),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    final campaign = Campaign(
      id: 'CAM-${DateTime.now().millisecondsSinceEpoch}',
      businessId: widget.business.id,
      title: title,
      description: description,
      campaignType: campaignType,
      rewardType: rewardType,
      rewardValue: rewardValue,
      rewardDescription: rewardDescription,
      requiredAmount: requiredAmount,
      requiredVisitCount: requiredVisitCount,
      requiredPoints: requiredPoints,
      requireConsecutiveDays: requireConsecutiveDays,
      isActive: isActive,
      autoApply: autoApply,
      startDate: startDate,
      endDate: endDate,
      emailSubject: emailSubject,
      emailBody: emailBody,
      createdAt: DateTime.now(),
    );

    await CampaignService.addCampaign(campaign);

    if (!mounted) return;

    setState(() {
      isSaving = false;
    });

    Navigator.pop(context);
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    rewardValueController.dispose();
    rewardDescriptionController.dispose();
    requiredAmountController.dispose();
    requiredVisitCountController.dispose();
    requiredPointsController.dispose();
    emailSubjectController.dispose();
    emailBodyController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 22,
        right: 22,
        top: 22,
        bottom: MediaQuery.of(context).viewInsets.bottom + 22,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Yeni Kampanya',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 18),

            TextField(
              controller: titleController,
              decoration: const InputDecoration(
                labelText: 'Kampanya Başlığı',
                hintText: 'Örn: 3 Gün Üst Üste Gelene 500 Puan',
              ),
            ),

            const SizedBox(height: 14),

            TextField(
              controller: descriptionController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Açıklama',
                hintText: 'Kampanya şartlarını yazın',
              ),
            ),

            const SizedBox(height: 14),

            DropdownButtonFormField<String>(
              initialValue: campaignType,
              decoration: const InputDecoration(labelText: 'Kampanya Türü'),
              items: const [
                DropdownMenuItem(
                  value: 'spending',
                  child: Text('Harcama Bazlı'),
                ),
                DropdownMenuItem(value: 'visit', child: Text('Ziyaret Bazlı')),
                DropdownMenuItem(value: 'point', child: Text('Puan Bazlı')),
                DropdownMenuItem(value: 'birthday', child: Text('Doğum Günü')),
                DropdownMenuItem(value: 'manual', child: Text('Manuel')),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  campaignType = value;

                  if (campaignType == 'birthday') {
                    rewardType = 'point';

                    if (titleController.text.trim().isEmpty) {
                      titleController.text = 'Doğum Günü Hediyesi';
                    }

                    if (descriptionController.text.trim().isEmpty) {
                      descriptionController.text =
                          'Doğum gününde müşteriye otomatik TL puan yüklenir.';
                    }

                    if (rewardValueController.text.trim().isEmpty) {
                      rewardValueController.text = '500';
                    }

                    if (rewardDescriptionController.text.trim().isEmpty) {
                      rewardDescriptionController.text =
                          '500 TL doğum günü puanı';
                    }

                    if (emailSubjectController.text.trim().isEmpty) {
                      emailSubjectController.text =
                          'Doğum günü hediyeniz hesabınıza yüklendi';
                    }

                    if (emailBodyController.text.trim().isEmpty) {
                      emailBodyController.text =
                          'Mutlu yıllar! Doğum gününüze özel 500 TL puan hesabınıza tanımlandı.';
                    }
                  }
                });
              },
            ),

            const SizedBox(height: 14),

            DropdownButtonFormField<String>(
              initialValue: rewardType,
              decoration: const InputDecoration(labelText: 'Ödül Türü'),
              items: const [
                DropdownMenuItem(value: 'point', child: Text('Ekstra Puan')),
                DropdownMenuItem(value: 'gift', child: Text('Hediye Ürün')),
                DropdownMenuItem(value: 'discount', child: Text('İndirim')),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  rewardType = value;
                });
              },
            ),

            const SizedBox(height: 14),

            TextField(
              controller: rewardValueController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: rewardType == 'point'
                    ? 'Ödül Puanı'
                    : rewardType == 'discount'
                    ? 'İndirim Oranı'
                    : 'Hediye Adedi',
                hintText: rewardType == 'point'
                    ? 'Örn: 500'
                    : rewardType == 'discount'
                    ? 'Örn: 10'
                    : 'Örn: 1',
              ),
            ),

            const SizedBox(height: 14),

            TextField(
              controller: rewardDescriptionController,
              decoration: const InputDecoration(
                labelText: 'Ödül Açıklaması',
                hintText: 'Örn: 1 Kahve Bedava, 500 Puan, %10 İndirim',
              ),
            ),

            const SizedBox(height: 18),

            if (campaignType == 'spending')
              TextField(
                controller: requiredAmountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Minimum Harcama Tutarı',
                  hintText: 'Örn: 5000',
                ),
              ),

            if (campaignType == 'visit') ...[
              TextField(
                controller: requiredVisitCountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Gerekli Ziyaret Sayısı',
                  hintText: 'Örn: 3',
                ),
              ),
              SwitchListTile(
                value: requireConsecutiveDays,
                onChanged: (value) {
                  setState(() {
                    requireConsecutiveDays = value;
                  });
                },
                title: const Text('Üst üste gün şartı olsun'),
              ),
            ],

            if (campaignType == 'point')
              TextField(
                controller: requiredPointsController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Gerekli Puan',
                  hintText: 'Örn: 100',
                ),
              ),

            const SizedBox(height: 14),

            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.date_range, color: Colors.deepPurple),
              title: const Text('Başlangıç Tarihi'),
              subtitle: Text(formatDate(startDate)),
              trailing: const Icon(Icons.chevron_right),
              onTap: selectStartDate,
            ),

            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(
                Icons.event_available,
                color: Colors.deepPurple,
              ),
              title: const Text('Bitiş Tarihi'),
              subtitle: Text(formatDate(endDate)),
              trailing: const Icon(Icons.chevron_right),
              onTap: selectEndDate,
            ),

            if (campaignType == 'birthday') ...[
              const SizedBox(height: 14),
              TextField(
                controller: emailSubjectController,
                decoration: const InputDecoration(
                  labelText: 'Müşteriye Gidecek Mail Başlığı',
                  hintText: 'Örn: Doğum günü hediyeniz hesabınıza yüklendi',
                ),
              ),
              const SizedBox(height: 14),
              TextField(
                controller: emailBodyController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Müşteriye Gidecek Mail Metni',
                  hintText:
                      'Örn: Mutlu yıllar! 500 TL puan hesabınıza tanımlandı.',
                ),
              ),
            ],

            SwitchListTile(
              value: autoApply,
              onChanged: (value) {
                setState(() {
                  autoApply = value;
                });
              },
              title: const Text('Otomatik Uygulansın'),
              subtitle: const Text(
                'Şartlar sağlanınca sistem ödülü otomatik verir',
              ),
            ),

            SwitchListTile(
              value: isActive,
              onChanged: (value) {
                setState(() {
                  isActive = value;
                });
              },
              title: const Text('Kampanya Aktif'),
            ),

            const SizedBox(height: 18),

            Row(
              children: [
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: OutlinedButton.icon(
                      onPressed: isSaving ? null : () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                      label: const Text('İptal'),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: SizedBox(
                    height: 52,
                    child: ElevatedButton(
                      onPressed: isSaving ? null : saveCampaign,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.deepPurple,
                        foregroundColor: Colors.white,
                      ),
                      child: Text(isSaving ? 'Kaydediliyor...' : 'Kaydet'),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
