import 'package:flutter/material.dart';

import '../../models/business.dart';
import '../../models/campaign_product.dart';
import '../../services/campaign_product_service.dart';

class CampaignProductsScreen extends StatelessWidget {
  final Business business;

  const CampaignProductsScreen({
    super.key,
    required this.business,
  });

  void openAddProductSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => AddCampaignProductSheet(
        business: business,
      ),
    );
  }

  Future<void> deleteProduct(
    BuildContext context,
    CampaignProduct product,
  ) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ürünü silmek istiyor musunuz?'),
        content: Text('${product.name} silinecek.'),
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

    await CampaignProductService.deleteProduct(product.id);
  }

  void openEditProductSheet(
    BuildContext context,
    CampaignProduct product,
  ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => AddCampaignProductSheet(
        business: business,
        existingProduct: product,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('Kampanyalı Ürünler'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        onPressed: () => openAddProductSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Yeni Ürün'),
      ),
      body: StreamBuilder<List<CampaignProduct>>(
        stream: CampaignProductService.watchProductsByBusiness(
          business.id,
        ),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Ürünler yüklenemedi'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final products = snapshot.data!;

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
                      Icons.local_bar,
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
                      'Kampanya yapılacak ürünleri burada tanımlayın.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              if (products.isEmpty)
                const Text(
                  'Henüz ürün yok. Sağ alttan Corona, Kahve, Tatlı gibi ürün ekleyin.',
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                )
              else
                ...products.map(
                  (product) => Card(
                    margin: const EdgeInsets.only(bottom: 14),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(18),
                      leading: CircleAvatar(
                        backgroundColor:
                            product.isActive ? Colors.green : Colors.grey,
                        child: const Icon(
                          Icons.local_offer,
                          color: Colors.white,
                        ),
                      ),
                      title: Text(
                        product.name,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'Kategori: ${product.category}\n'
                        'Açıklama: ${product.description.isEmpty ? "-" : product.description}\n'
                        'Durum: ${product.isActive ? "Aktif" : "Pasif"}',
                      ),
                      trailing: Wrap(
                        spacing: 8,
                        children: [
                          IconButton(
                            icon: const Icon(
                              Icons.edit,
                              color: Colors.deepPurple,
                            ),
                            onPressed: () => openEditProductSheet(
                              context,
                              product,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.delete,
                              color: Colors.red,
                            ),
                            onPressed: () => deleteProduct(
                              context,
                              product,
                            ),
                          ),
                        ],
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

class AddCampaignProductSheet extends StatefulWidget {
  final Business business;
  final CampaignProduct? existingProduct;

  const AddCampaignProductSheet({
    super.key,
    required this.business,
    this.existingProduct,
  });

  @override
  State<AddCampaignProductSheet> createState() =>
      _AddCampaignProductSheetState();
}

class _AddCampaignProductSheetState extends State<AddCampaignProductSheet> {
  final nameController = TextEditingController();
  final categoryController = TextEditingController();
  final descriptionController = TextEditingController();

  bool isActive = true;
  bool isSaving = false;

  bool get isEditMode => widget.existingProduct != null;

  @override
  void initState() {
    super.initState();

    final product = widget.existingProduct;

    if (product != null) {
      nameController.text = product.name;
      categoryController.text = product.category;
      descriptionController.text = product.description;
      isActive = product.isActive;
    }
  }

  Future<void> saveProduct() async {
    final name = nameController.text.trim();
    final category = categoryController.text.trim();
    final description = descriptionController.text.trim();

    if (name.isEmpty || category.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ürün adı ve kategori giriniz')),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    if (isEditMode) {
      final updatedProduct = widget.existingProduct!.copyWith(
        name: name,
        category: category,
        description: description,
        isActive: isActive,
      );

      await CampaignProductService.updateProduct(updatedProduct);
    } else {
      final product = CampaignProduct(
        id: 'CP-${DateTime.now().millisecondsSinceEpoch}',
        businessId: widget.business.id,
        name: name,
        category: category,
        description: description,
        isActive: isActive,
        createdAt: DateTime.now(),
      );

      await CampaignProductService.addProduct(product);
    }

    if (!mounted) return;

    Navigator.pop(context);
  }

  @override
  void dispose() {
    nameController.dispose();
    categoryController.dispose();
    descriptionController.dispose();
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
            Text(
              isEditMode ? 'Ürünü Düzenle' : 'Yeni Kampanyalı Ürün',
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 18),

            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Ürün Adı',
                hintText: 'Corona, Efes, Kahve, Tatlı...',
              ),
            ),

            const SizedBox(height: 14),

            TextField(
              controller: categoryController,
              decoration: const InputDecoration(
                labelText: 'Kategori',
                hintText: 'Bira, Kahve, Tatlı, Yemek...',
              ),
            ),

            const SizedBox(height: 14),

            TextField(
              controller: descriptionController,
              maxLines: 2,
              decoration: const InputDecoration(
                labelText: 'Açıklama',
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
              title: const Text('Ürün Aktif'),
            ),

            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: isSaving ? null : saveProduct,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                ),
                child: Text(
                  isSaving
                      ? 'Kaydediliyor...'
                      : isEditMode
                          ? 'Değişiklikleri Kaydet'
                          : 'Ürünü Kaydet',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}