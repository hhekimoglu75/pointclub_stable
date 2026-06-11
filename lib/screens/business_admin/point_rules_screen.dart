import 'package:flutter/material.dart';
import '../../models/business.dart';
import '../../models/point_rule.dart';
import '../../services/point_rule_service.dart';

class PointRulesScreen extends StatelessWidget {
  final Business business;

  const PointRulesScreen({
    super.key,
    required this.business,
  });

  void openAddRuleSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => AddPointRuleSheet(
        business: business,
      ),
    );
  }

  Future<void> deleteRule(BuildContext context, PointRule rule) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Kuralı silmek istiyor musunuz?'),
        content: Text(
          '${rule.minAmount.toStringAsFixed(0)} - ${rule.maxAmount.toStringAsFixed(0)} arası %${rule.pointPercent} kuralı silinecek.',
        ),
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

    await PointRuleService.deleteRule(rule.id);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('Puanlama Sistemi'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        onPressed: () => openAddRuleSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Yeni Kural'),
      ),
      body: StreamBuilder<List<PointRule>>(
        stream: PointRuleService.watchRulesByBusiness(business.id),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Puan kuralları yüklenemedi'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final rules = snapshot.data!;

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
                    const Icon(Icons.stars, color: Colors.white, size: 42),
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
                      'Hesap tutarına göre farklı puan yüzdeleri tanımlayın.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              if (rules.isEmpty)
                const Text(
                  'Henüz puan kuralı yok. Sağ alttan yeni kural ekleyin.',
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                )
              else
                ...rules.map(
                  (rule) => Card(
                    margin: const EdgeInsets.only(bottom: 14),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(18),
                      leading: CircleAvatar(
                        backgroundColor:
                            rule.isActive ? Colors.green : Colors.grey,
                        child: const Icon(Icons.percent, color: Colors.white),
                      ),
                      title: Text(
                        '${rule.minAmount.toStringAsFixed(0)} - ${rule.maxAmount.toStringAsFixed(0)} TL',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'Puan Oranı: %${rule.pointPercent}\n'
                        'Durum: ${rule.isActive ? "Aktif" : "Pasif"}',
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () => deleteRule(context, rule),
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

class AddPointRuleSheet extends StatefulWidget {
  final Business business;

  const AddPointRuleSheet({
    super.key,
    required this.business,
  });

  @override
  State<AddPointRuleSheet> createState() => _AddPointRuleSheetState();
}

class _AddPointRuleSheetState extends State<AddPointRuleSheet> {
  final minController = TextEditingController();
  final maxController = TextEditingController();
  final percentController = TextEditingController();

  bool isActive = true;
  bool isSaving = false;

  Future<void> saveRule() async {
    final minAmount = double.tryParse(
      minController.text.trim().replaceAll(',', '.'),
    );
    final maxAmount = double.tryParse(
      maxController.text.trim().replaceAll(',', '.'),
    );
    final percent = double.tryParse(
      percentController.text.trim().replaceAll(',', '.'),
    );

    if (minAmount == null ||
        maxAmount == null ||
        percent == null ||
        minAmount < 0 ||
        maxAmount <= minAmount ||
        percent < 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Geçerli min, max ve yüzde giriniz'),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    final rule = PointRule(
      id: 'PR-${DateTime.now().millisecondsSinceEpoch}',
      businessId: widget.business.id,
      minAmount: minAmount,
      maxAmount: maxAmount,
      pointPercent: percent,
      isActive: isActive,
      createdAt: DateTime.now(),
    );

    await PointRuleService.addRule(rule);

    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  void dispose() {
    minController.dispose();
    maxController.dispose();
    percentController.dispose();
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
              'Yeni Puan Kuralı',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 18),

            TextField(
              controller: minController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Minimum Tutar',
                hintText: 'Örn: 0',
              ),
            ),

            const SizedBox(height: 14),

            TextField(
              controller: maxController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Maksimum Tutar',
                hintText: 'Örn: 1000',
              ),
            ),

            const SizedBox(height: 14),

            TextField(
              controller: percentController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                labelText: 'Puan Yüzdesi',
                hintText: 'Örn: 1',
                helperText: 'Örn: 1000 TL için %1 = 10 puan',
              ),
            ),

            const SizedBox(height: 14),

            SwitchListTile(
              value: isActive,
              onChanged: (value) {
                setState(() {
                  isActive = value;
                });
              },
              title: const Text('Kural Aktif'),
            ),

            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: isSaving ? null : saveRule,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                ),
                child: Text(isSaving ? 'Kaydediliyor...' : 'Kuralı Kaydet'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}