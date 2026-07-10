import 'dart:convert';
import 'package:flutter/material.dart';

import '../../models/customer.dart';
import '../../models/business.dart';
import '../../models/point_transaction.dart';

import '../../services/customer_service.dart';
import '../../services/point_rule_service.dart';
import '../../services/point_transaction_service.dart';
import '../../services/campaign_engine_service.dart';
import '../../utils/camera_access.dart';
import 'customer_qr_scanner_screen.dart';

class QrTransactionScreen extends StatefulWidget {
  final Business business;

  const QrTransactionScreen({super.key, required this.business});

  @override
  State<QrTransactionScreen> createState() => _QrTransactionScreenState();
}

class _QrTransactionScreenState extends State<QrTransactionScreen> {
  Customer? selectedCustomer;

  final searchController = TextEditingController();
  final amountController = TextEditingController();
  String searchText = '';

  double calculatedPercent = 0;
  int calculatedPoints = 0;
  int campaignBonusPoints = 0;

  bool isSaving = false;

  Customer? customerFromQr(String qrData, List<Customer> customers) {
    try {
      final data = jsonDecode(qrData);

      final customerId = (data['customerId'] ?? '').toString();
      final phone = (data['phone'] ?? '').toString();
      final email = (data['email'] ?? '').toString().toLowerCase();

      for (final customer in customers) {
        if (customer.id == customerId ||
            customer.phone == phone ||
            customer.email.toLowerCase() == email) {
          return customer;
        }
      }
    } catch (_) {
      for (final customer in customers) {
        if (qrData.contains(customer.id) ||
            qrData.contains(customer.phone) ||
            qrData.contains(customer.email)) {
          return customer;
        }
      }
    }

    return null;
  }

  Future<void> scanCustomerQr(List<Customer> customers) async {
    if (!await confirmCameraAccess(context)) return;
    if (!mounted) return;

    final qrData = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (context) => const CustomerQrScannerScreen()),
    );

    if (qrData == null || qrData.isEmpty) return;

    final customer = customerFromQr(qrData, customers);

    if (!mounted) return;

    if (customer == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('QR koddan müşteri bulunamadı')),
      );
      return;
    }

    setState(() {
      selectedCustomer = customer;
      searchController.text = customer.fullName;
      searchText = '';
      campaignBonusPoints = 0;
    });

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text('${customer.fullName} seçildi')));
  }

  Future<void> calculatePoints() async {
    final amount = double.tryParse(
      amountController.text.trim().replaceAll(',', '.'),
    );

    if (amount == null || amount <= 0) {
      setState(() {
        calculatedPercent = 0;
        calculatedPoints = 0;
      });
      return;
    }

    final percent = await PointRuleService.calculatePointPercent(
      widget.business.id,
      amount,
    );

    if (!mounted) return;

    setState(() {
      calculatedPercent = percent;
      calculatedPoints = ((amount * percent) / 100).round();
    });
  }

  Future<void> saveTransaction() async {
    final amount = double.tryParse(
      amountController.text.trim().replaceAll(',', '.'),
    );

    if (selectedCustomer == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Lütfen müşteri seçin')));
      return;
    }

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Geçerli hesap tutarı girin')),
      );
      return;
    }

    await calculatePoints();

    if (!mounted) return;

    if (calculatedPoints <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bu tutar için aktif TL kuralı bulunamadı'),
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final baseUpdatedCustomer = selectedCustomer!.copyWith(
        totalPoints: selectedCustomer!.totalPoints + calculatedPoints,
      );

      await CustomerService.updateCustomer(
        baseUpdatedCustomer,
        widget.business.id,
      );

      final transaction = PointTransaction(
        id: 'PT-${DateTime.now().millisecondsSinceEpoch}',
        businessId: widget.business.id,
        businessName: widget.business.name,
        customerId: selectedCustomer!.id,
        customerName: selectedCustomer!.fullName,
        customerPhone: selectedCustomer!.phone,
        amountPaid: amount,
        pointPercent: calculatedPercent,
        earnedPoints: calculatedPoints,
        type: 'earn',
        note: 'Hesap üzerinden TL kazanımı',
        createdAt: DateTime.now(),
      );

      await PointTransactionService.addTransaction(transaction);

      final bonusPoints = await CampaignEngineService.applyCampaignsAfterPurchase(
        business: widget.business,
        customer: baseUpdatedCustomer,
        amountPaid: amount,
      );

      if (!mounted) return;

      final finalCustomer = baseUpdatedCustomer.copyWith(
        totalPoints: baseUpdatedCustomer.totalPoints + bonusPoints,
      );

      setState(() {
        isSaving = false;
        selectedCustomer = finalCustomer;
        campaignBonusPoints = bonusPoints;
        amountController.clear();
        calculatedPercent = 0;
        calculatedPoints = 0;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            bonusPoints > 0
                ? '${finalCustomer.fullName} hesabına TL eklendi. Kampanya bonusu: $bonusPoints TL'
                : '${finalCustomer.fullName} hesabına TL eklendi',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => isSaving = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('İşlem kaydedilemedi: $e')),
      );
    }
  }

  @override
  void dispose() {
    searchController.dispose();
    amountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('Müşteri İşlemi'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<Customer>>(
        stream: CustomerService.watchCustomersByBusiness(widget.business.id),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Müşteriler yüklenemedi'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final customers = snapshot.data!;

          return ListView(
            padding: const EdgeInsets.all(24),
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
                      Icons.qr_code_scanner,
                      color: Colors.white,
                      size: 42,
                    ),
                    const SizedBox(height: 14),
                    Text(
                      widget.business.name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Müşteri seç, hesap tutarını gir, sistem TL bakiyesini ve kampanyayı otomatik hesaplasın.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: () => scanCustomerQr(customers),
                  icon: const Icon(Icons.qr_code_scanner),
                  label: const Text('Müşteri QR Kodunu Okut'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),

              const SizedBox(height: 16),

              TextField(
                controller: searchController,
                decoration: const InputDecoration(
                  labelText: 'Müşteri Ara',
                  hintText: 'Ad, telefon veya e-posta yazın',
                  prefixIcon: Icon(Icons.search),
                ),
                onChanged: (value) {
                  setState(() {
                    searchText = value.trim().toLowerCase();
                    selectedCustomer = null;
                  });
                },
              ),

              const SizedBox(height: 14),

              if (customers.isEmpty)
                const Text(
                  'Henüz kayıtlı müşteri yok. Önce müşteri bu işletmeye üye olmalı.',
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                )
              else ...[
                Builder(
                  builder: (context) {
                    final uniqueCustomers = {
                      for (final customer in customers) customer.id: customer,
                    }.values.toList();

                    final filteredCustomers = searchText.isEmpty
                        ? uniqueCustomers
                        : uniqueCustomers.where((customer) {
                            return customer.fullName.toLowerCase().contains(
                                  searchText,
                                ) ||
                                customer.phone.toLowerCase().contains(
                                  searchText,
                                ) ||
                                customer.email.toLowerCase().contains(
                                  searchText,
                                );
                          }).toList();

                    if (filteredCustomers.isEmpty) {
                      return const Text(
                        'Bu aramaya uygun müşteri bulunamadı.',
                        style: TextStyle(color: Colors.black54),
                      );
                    }

                    return Column(
                      children: filteredCustomers.map((customer) {
                        final isSelected = selectedCustomer?.id == customer.id;

                        return Card(
                          color: isSelected ? const Color(0xFFEDE7F6) : null,
                          child: ListTile(
                            leading: CircleAvatar(
                              backgroundColor: isSelected
                                  ? Colors.green
                                  : Colors.deepPurple,
                              child: Icon(
                                isSelected ? Icons.check : Icons.person,
                                color: Colors.white,
                              ),
                            ),
                            title: Text(customer.fullName),
                            subtitle: Text(
                              '${customer.phone}\n${customer.email}\n${customer.totalPoints} TL',
                            ),
                            isThreeLine: true,
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () {
                              setState(() {
                                selectedCustomer = customer;
                                campaignBonusPoints = 0;
                              });
                            },
                          ),
                        );
                      }).toList(),
                    );
                  },
                ),
              ],

              const SizedBox(height: 20),

              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                onChanged: (_) => calculatePoints(),
                decoration: const InputDecoration(
                  labelText: 'Hesap Tutarı',
                  hintText: 'Örn: 10000',
                  prefixIcon: Icon(Icons.payments),
                  helperText:
                      'TL yüzdesi, işletmenin puanlama kurallarına göre hesaplanır.',
                ),
              ),

              const SizedBox(height: 24),

              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Icon(Icons.stars, color: Colors.amber, size: 42),
                      const SizedBox(height: 12),
                      Text(
                        '$calculatedPoints TL',
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        calculatedPercent <= 0
                            ? 'Bu tutar için TL kuralı yok'
                            : 'Uygulanan oran: %$calculatedPercent',
                        style: const TextStyle(color: Colors.black54),
                      ),
                      if (campaignBonusPoints > 0) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Kampanya Bonusu: +$campaignBonusPoints TL',
                          style: const TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              SizedBox(
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: isSaving ? null : saveTransaction,
                  icon: const Icon(Icons.add_circle),
                  label: Text(isSaving ? "Kaydediliyor..." : "TL Yükle"),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.deepPurple,
                    foregroundColor: Colors.white,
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
