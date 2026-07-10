import 'package:flutter/material.dart';

import '../../models/business.dart';
import '../../models/customer.dart';
import '../../models/campaign_product.dart';

import '../../services/customer_service.dart';
import '../../services/campaign_product_service.dart';
import '../../services/customer_product_counter_service.dart';

class ProductCounterScreen extends StatefulWidget {
  final Business business;

  const ProductCounterScreen({super.key, required this.business});

  @override
  State<ProductCounterScreen> createState() => _ProductCounterScreenState();
}

class _ProductCounterScreenState extends State<ProductCounterScreen> {
  String? selectedCustomerId;
  String? selectedProductId;

  Customer? selectedCustomer;
  CampaignProduct? selectedProduct;

  final addedCountController = TextEditingController(text: '1');
  final targetCountController = TextEditingController(text: '5');

  bool isSaving = false;

  Future<void> saveCounter() async {
    final addedCount = int.tryParse(addedCountController.text.trim()) ?? 0;
    final targetCount = int.tryParse(targetCountController.text.trim()) ?? 0;

    if (selectedCustomer == null || selectedProduct == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Müşteri ve ürün seçiniz')));
      return;
    }

    if (addedCount <= 0) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Geçerli adet giriniz')));
      return;
    }

    if (targetCount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Geçerli hedef adet giriniz')),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    await CustomerProductCounterService.addOrUpdateCounter(
      businessId: widget.business.id,
      customerId: selectedCustomer!.id,
      customerName: selectedCustomer!.fullName,
      productId: selectedProduct!.id,
      productName: selectedProduct!.name,
      targetCount: targetCount,
      addedCount: addedCount,
    );

    if (!mounted) return;

    setState(() {
      isSaving = false;
      addedCountController.text = '1';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          '${selectedCustomer!.fullName} için ${selectedProduct!.name} sayacı güncellendi',
        ),
      ),
    );
  }

  @override
  void dispose() {
    addedCountController.dispose();
    targetCountController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('Ürün Sayacı'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: ListView(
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
                const Icon(Icons.local_bar, color: Colors.white, size: 42),
                const SizedBox(height: 14),
                Text(
                  widget.business.name,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Müşterinin ürün tüketimini ekleyin. Hedef adet kampanya tanımından otomatik alınacak.',
                  style: TextStyle(color: Colors.white70),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          StreamBuilder<List<Customer>>(
            stream: CustomerService.watchCustomersByBusiness(
              widget.business.id,
            ),
            builder: (context, snapshot) {
              final customers = snapshot.data ?? [];

              final hasSelectedCustomer = customers.any(
                (customer) => customer.id == selectedCustomerId,
              );

              return DropdownButtonFormField<String>(
                initialValue: hasSelectedCustomer ? selectedCustomerId : null,
                decoration: const InputDecoration(
                  labelText: 'Müşteri Seç',
                  prefixIcon: Icon(Icons.person),
                ),
                items: customers.map((customer) {
                  return DropdownMenuItem<String>(
                    value: customer.id,
                    child: Text(customer.fullName),
                  );
                }).toList(),
                onChanged: (value) {
                  final foundCustomer = customers.where(
                    (customer) => customer.id == value,
                  );

                  setState(() {
                    selectedCustomerId = value;
                    selectedCustomer = foundCustomer.isEmpty
                        ? null
                        : foundCustomer.first;
                  });
                },
              );
            },
          ),

          const SizedBox(height: 16),

          StreamBuilder<List<CampaignProduct>>(
            stream: CampaignProductService.watchProductsByBusiness(
              widget.business.id,
            ),
            builder: (context, snapshot) {
              final products = (snapshot.data ?? [])
                  .where((product) => product.isActive)
                  .toList();

              final hasSelectedProduct = products.any(
                (product) => product.id == selectedProductId,
              );

              return DropdownButtonFormField<String>(
                initialValue: hasSelectedProduct ? selectedProductId : null,
                decoration: const InputDecoration(
                  labelText: 'Ürün Seç',
                  prefixIcon: Icon(Icons.local_offer),
                ),
                items: products.map((product) {
                  return DropdownMenuItem<String>(
                    value: product.id,
                    child: Text('${product.name} - ${product.category}'),
                  );
                }).toList(),
                onChanged: (value) {
                  final foundProduct = products.where(
                    (product) => product.id == value,
                  );

                  setState(() {
                    selectedProductId = value;
                    selectedProduct = foundProduct.isEmpty
                        ? null
                        : foundProduct.first;
                  });
                },
              );
            },
          ),

          const SizedBox(height: 16),

          TextField(
            controller: addedCountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Eklenecek Adet',
              hintText: '1',
              helperText: 'Bu işlemde müşteri kaç adet aldı/içti?',
              prefixIcon: Icon(Icons.add),
            ),
          ),

          const SizedBox(height: 16),

          TextField(
            controller: targetCountController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'Hedef Adet',
              hintText: '5',
              helperText: 'Örn: 5 kahve tamamlanınca ödül hakkı oluşur',
              prefixIcon: Icon(Icons.flag),
            ),
          ),

          const SizedBox(height: 24),

          SizedBox(
            height: 55,
            child: ElevatedButton.icon(
              onPressed: isSaving ? null : saveCounter,
              icon: const Icon(Icons.save),
              label: Text(isSaving ? 'Kaydediliyor...' : 'Sayaca Ekle'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.deepPurple,
                foregroundColor: Colors.white,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
