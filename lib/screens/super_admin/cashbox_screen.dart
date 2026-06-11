import 'package:flutter/material.dart';
import '../../models/business.dart';
import '../../models/payment.dart';
import '../../services/business_service.dart';
import '../../services/payment_service.dart';

class CashboxScreen extends StatefulWidget {
  const CashboxScreen({super.key});

  @override
  State<CashboxScreen> createState() => _CashboxScreenState();
}

class _CashboxScreenState extends State<CashboxScreen> {
  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  String paymentMethodText(String method) {
    switch (method) {
      case 'cash':
        return 'Nakit';
      case 'bank':
        return 'Banka';
      case 'wise':
        return 'Wise';
      case 'pos':
        return 'POS';
      case 'crypto':
        return 'Kripto';
      default:
        return method;
    }
  }

  double totalPayments(List<Payment> payments) {
    double total = 0;
    for (final payment in payments) {
      total += payment.amount;
    }
    return total;
  }

  void openAddPaymentSheet(List<Business> businesses) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (context) => AddPaymentSheet(
        businesses: businesses,
      ),
    );
  }

  Future<void> confirmDeletePayment(Payment payment) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Tahsilatı silmek istiyor musunuz?'),
        content: Text(
          '${payment.businessName} için ${payment.amount.toStringAsFixed(2)} ${payment.currency} tahsilat silinecek.',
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

    await PaymentService.deletePayment(payment.id);

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Tahsilat silindi')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Business>>(
      stream: BusinessService.watchAllBusinesses(),
      builder: (context, businessSnapshot) {
        final businesses = businessSnapshot.data ?? [];

        return Scaffold(
          backgroundColor: const Color(0xFFF8F5FF),
          appBar: AppBar(
            title: const Text('Kasa / Tahsilatlar'),
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
          ),
          floatingActionButton: FloatingActionButton.extended(
            backgroundColor: Colors.deepPurple,
            foregroundColor: Colors.white,
            onPressed: businesses.isEmpty
                ? null
                : () => openAddPaymentSheet(businesses),
            icon: const Icon(Icons.add),
            label: const Text('Tahsilat Ekle'),
          ),
          body: StreamBuilder<List<Payment>>(
            stream: PaymentService.watchAllPayments(),
            builder: (context, paymentSnapshot) {
              if (paymentSnapshot.hasError) {
                return const Center(child: Text('Tahsilatlar yüklenemedi'));
              }

              if (!paymentSnapshot.hasData) {
                return const Center(child: CircularProgressIndicator());
              }

              final payments = paymentSnapshot.data!;
              final total = totalPayments(payments);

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
                          Icons.account_balance_wallet,
                          color: Colors.white,
                          size: 42,
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Toplam Tahsilat',
                          style: TextStyle(color: Colors.white70),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          total.toStringAsFixed(2),
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Farklı para birimleri ayrı raporda detaylandırılacak.',
                          style: TextStyle(color: Colors.white70, fontSize: 12),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 22),

                  const Text(
                    'Tahsilat Geçmişi',
                    style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  if (payments.isEmpty)
                    const Text('Henüz tahsilat yok')
                  else
                    ...payments.map(
                      (payment) => Card(
                        margin: const EdgeInsets.only(bottom: 14),
                        child: ListTile(
                          contentPadding: const EdgeInsets.all(18),
                          leading: const CircleAvatar(
                            backgroundColor: Colors.green,
                            child: Icon(Icons.payments, color: Colors.white),
                          ),
                          title: Text(
                            payment.businessName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            'Tutar: ${payment.amount.toStringAsFixed(2)} ${payment.currency}\n'
                            'Yöntem: ${paymentMethodText(payment.paymentMethod)}\n'
                            'Tarih: ${formatDate(payment.paymentDate)}\n'
                            'Not: ${payment.note.isEmpty ? "-" : payment.note}',
                          ),
                          trailing: IconButton(
                            icon: const Icon(Icons.delete, color: Colors.red),
                            onPressed: () => confirmDeletePayment(payment),
                          ),
                        ),
                      ),
                    ),

                  const SizedBox(height: 80),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class AddPaymentSheet extends StatefulWidget {
  final List<Business> businesses;

  const AddPaymentSheet({
    super.key,
    required this.businesses,
  });

  @override
  State<AddPaymentSheet> createState() => _AddPaymentSheetState();
}

class _AddPaymentSheetState extends State<AddPaymentSheet> {
  Business? selectedBusiness;
  final amountController = TextEditingController();
  final noteController = TextEditingController();

  String selectedCurrency = 'TRY';
  String selectedMethod = 'cash';
  DateTime selectedDate = DateTime.now();
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.businesses.isNotEmpty) {
      selectedBusiness = widget.businesses.first;
      selectedCurrency = selectedBusiness!.contractCurrency;
    }
  }

  String formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year}';
  }

  Future<void> selectPaymentDate() async {
    final selected = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2024),
      lastDate: DateTime(2100),
    );

    if (selected != null) {
      setState(() {
        selectedDate = selected;
      });
    }
  }

  Future<void> savePayment() async {
    final amount = double.tryParse(
      amountController.text.trim().replaceAll(',', '.'),
    );

    if (selectedBusiness == null || amount == null || amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('İşletme ve geçerli tutar giriniz')),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    final payment = Payment(
      id: 'PAY-${DateTime.now().millisecondsSinceEpoch}',
      businessId: selectedBusiness!.id,
      businessName: selectedBusiness!.name,
      amount: amount,
      currency: selectedCurrency,
      paymentMethod: selectedMethod,
      paymentDate: selectedDate,
      note: noteController.text.trim(),
      createdAt: DateTime.now(),
    );

    await PaymentService.addPayment(payment);

    if (!mounted) return;

    setState(() {
      isSaving = false;
    });

    Navigator.pop(context);
  }

  @override
  void dispose() {
    amountController.dispose();
    noteController.dispose();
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
              'Tahsilat Ekle',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 18),

            DropdownButtonFormField<Business>(
              value: selectedBusiness,
              decoration: const InputDecoration(labelText: 'İşletme'),
              items: widget.businesses
                  .map(
                    (business) => DropdownMenuItem(
                      value: business,
                      child: Text(business.name),
                    ),
                  )
                  .toList(),
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  selectedBusiness = value;
                  selectedCurrency = value.contractCurrency;
                });
              },
            ),

            const SizedBox(height: 14),

            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: amountController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Tahsilat Tutarı',
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                SizedBox(
                  width: 110,
                  child: DropdownButtonFormField<String>(
                    value: selectedCurrency,
                    decoration: const InputDecoration(labelText: 'Para'),
                    items: const [
                      DropdownMenuItem(value: 'TRY', child: Text('TRY')),
                      DropdownMenuItem(value: 'EUR', child: Text('EUR')),
                      DropdownMenuItem(value: 'USD', child: Text('USD')),
                    ],
                    onChanged: (value) {
                      if (value == null) return;
                      setState(() {
                        selectedCurrency = value;
                      });
                    },
                  ),
                ),
              ],
            ),

            const SizedBox(height: 14),

            DropdownButtonFormField<String>(
              value: selectedMethod,
              decoration: const InputDecoration(labelText: 'Ödeme Yeri / Şekli'),
              items: const [
                DropdownMenuItem(value: 'cash', child: Text('Nakit')),
                DropdownMenuItem(value: 'bank', child: Text('Banka')),
                DropdownMenuItem(value: 'wise', child: Text('Wise')),
                DropdownMenuItem(value: 'pos', child: Text('POS')),
                DropdownMenuItem(value: 'crypto', child: Text('Kripto')),
              ],
              onChanged: (value) {
                if (value == null) return;
                setState(() {
                  selectedMethod = value;
                });
              },
            ),

            const SizedBox(height: 14),

            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: const Icon(Icons.date_range, color: Colors.deepPurple),
              title: const Text('Tahsilat Tarihi'),
              subtitle: Text(formatDate(selectedDate)),
              trailing: const Icon(Icons.chevron_right),
              onTap: selectPaymentDate,
            ),

            const SizedBox(height: 14),

            TextField(
              controller: noteController,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Not',
                hintText: 'Örn: İlk taksit, yıllık ödeme, banka havalesi...',
              ),
            ),

            const SizedBox(height: 20),

            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: isSaving ? null : savePayment,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.deepPurple,
                  foregroundColor: Colors.white,
                ),
                child: Text(isSaving ? 'Kaydediliyor...' : 'Tahsilatı Kaydet'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}