import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

import '../../models/business.dart';
import '../../models/customer.dart';
import '../../models/point_transaction.dart';
import '../../utils/camera_access.dart';
import '../../services/customer_service.dart';
import 'customer_qr_scanner_screen.dart';

class BalanceSpendScreen extends StatefulWidget {
  final Business business;

  const BalanceSpendScreen({super.key, required this.business});

  @override
  State<BalanceSpendScreen> createState() => _BalanceSpendScreenState();
}

class _BalanceSpendScreenState extends State<BalanceSpendScreen> {
  final searchController = TextEditingController();
  final amountController = TextEditingController();
  final noteController = TextEditingController();

  Customer? selectedCustomer;
  String searchText = '';
  bool isSaving = false;

  Customer? customerFromQr(String qrData, List<Customer> customers) {
    try {
      final decoded = jsonDecode(qrData);

      if (decoded is Map<String, dynamic>) {
        final customerId = decoded['customerId']?.toString() ?? '';
        return customers
            .where((customer) => customer.id == customerId)
            .firstOrNull;
      }
    } catch (_) {
      return customers
          .where((customer) => qrData.contains(customer.id))
          .firstOrNull;
    }

    return null;
  }

  Future<void> scanCustomerQr(List<Customer> customers) async {
    if (!await confirmCameraAccess(context)) return;
    if (!mounted) return;

    final qrData = await Navigator.push<String>(
      context,
      MaterialPageRoute(builder: (_) => const CustomerQrScannerScreen()),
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
    });
  }

  Future<void> spendBalance() async {
    final customer = selectedCustomer;
    final amount = int.tryParse(amountController.text.trim());

    if (customer == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Lütfen müşteri seçin')));
      return;
    }

    if (amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Geçerli kullanılacak TL girin')),
      );
      return;
    }

    if (amount > customer.totalPoints) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Müşterinin bakiyesi yetersiz')),
      );
      return;
    }

    setState(() => isSaving = true);

    try {
      final updatedCustomer = customer.copyWith(
        totalPoints: customer.totalPoints - amount,
      );

      final transaction = PointTransaction(
        id: 'PT-${DateTime.now().millisecondsSinceEpoch}',
        businessId: widget.business.id,
        businessName: widget.business.name,
        customerId: customer.id,
        customerName: customer.fullName,
        customerPhone: customer.phone,
        amountPaid: amount.toDouble(),
        pointPercent: 0,
        earnedPoints: -amount,
        type: 'spend',
        note: noteController.text.trim().isEmpty
            ? 'Kasada TL kullanımı'
            : noteController.text.trim(),
        createdAt: DateTime.now(),
      );

      final batch = FirebaseFirestore.instance.batch();
      final customerData = updatedCustomer.toJson()
        ..['businessId'] = widget.business.id;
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
      await batch.commit();

      if (!mounted) return;

      setState(() {
        isSaving = false;
        selectedCustomer = updatedCustomer;
        amountController.clear();
        noteController.clear();
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${customer.fullName} bakiyesinden $amount TL düşüldü'),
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
    noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('TL Kullan'),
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
          final filteredCustomers = searchText.isEmpty
              ? customers
              : customers.where((customer) {
                  return customer.fullName.toLowerCase().contains(searchText) ||
                      customer.phone.toLowerCase().contains(searchText) ||
                      customer.email.toLowerCase().contains(searchText);
                }).toList();

          return ListView(
            padding: const EdgeInsets.all(24),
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
                    Icon(Icons.payments, color: Colors.white, size: 42),
                    SizedBox(height: 14),
                    Text(
                      'Kasada TL Kullan',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Müşterinin bakiyesinden indirim/ödeme kadar TL düş.',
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
              if (filteredCustomers.isEmpty)
                const Text('Müşteri bulunamadı.')
              else
                ...filteredCustomers.map((customer) {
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
                        '${customer.phone}\nBakiye: ${customer.totalPoints} TL',
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        setState(() {
                          selectedCustomer = customer;
                          searchController.text = customer.fullName;
                          searchText = '';
                        });
                      },
                    ),
                  );
                }),
              const SizedBox(height: 20),
              if (selectedCustomer != null)
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          selectedCustomer!.fullName,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Mevcut Bakiye: ${selectedCustomer!.totalPoints} TL',
                        ),
                      ],
                    ),
                  ),
                ),
              const SizedBox(height: 16),
              TextField(
                controller: amountController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Kullanılacak TL',
                  hintText: 'Örn: 250',
                  prefixIcon: Icon(Icons.remove_circle),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: noteController,
                maxLines: 2,
                decoration: const InputDecoration(
                  labelText: 'Not',
                  hintText: 'Örn: Kasada indirim olarak kullanıldı',
                  prefixIcon: Icon(Icons.note),
                ),
              ),
              const SizedBox(height: 24),
              SizedBox(
                height: 55,
                child: ElevatedButton.icon(
                  onPressed: isSaving ? null : spendBalance,
                  icon: const Icon(Icons.check_circle),
                  label: Text(isSaving ? 'Kaydediliyor...' : 'TL Kullan'),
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
