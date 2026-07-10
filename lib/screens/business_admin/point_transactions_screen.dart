import 'package:flutter/material.dart';
import '../../models/business.dart';
import '../../models/point_transaction.dart';
import '../../services/point_transaction_service.dart';

class PointTransactionsScreen extends StatelessWidget {
  final Business business;

  const PointTransactionsScreen({super.key, required this.business});

  String formatDateTime(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  Color transactionColor(PointTransaction transaction) {
    if (transaction.type == 'spend') return Colors.red;
    if (transaction.type == 'birthday_bonus') return Colors.purple;
    if (transaction.type == 'campaign_bonus') return Colors.orange;
    return Colors.green;
  }

  IconData transactionIcon(PointTransaction transaction) {
    if (transaction.type == 'spend') return Icons.remove_circle;
    if (transaction.type == 'birthday_bonus') return Icons.cake;
    if (transaction.type == 'campaign_bonus') return Icons.card_giftcard;
    return Icons.add_circle;
  }

  String transactionAmountText(PointTransaction transaction) {
    if (transaction.type == 'spend') {
      return '-${transaction.earnedPoints.abs()} TL';
    }

    return '+${transaction.earnedPoints.abs()} TL';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('TL Hareketleri'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<PointTransaction>>(
        stream: PointTransactionService.watchByBusiness(business.id),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('TL hareketleri yüklenemedi'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final transactions = snapshot.data!;

          if (transactions.isEmpty) {
            return const Center(
              child: Text(
                'Henüz TL hareketi yok',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
            );
          }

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
                      Icons.receipt_long,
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
                      'Müşterilere verilen TL işlemleri',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              ...transactions.map((transaction) {
                final color = transactionColor(transaction);

                return Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(18),
                    leading: CircleAvatar(
                      backgroundColor: color,
                      child: Icon(
                        transactionIcon(transaction),
                        color: Colors.white,
                      ),
                    ),
                    title: Text(
                      transaction.customerName,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(
                      'Telefon: ${transaction.customerPhone}\n'
                      'Hesap: ${transaction.amountPaid.toStringAsFixed(2)} TL\n'
                      'Oran: %${transaction.pointPercent}\n'
                      'Tarih: ${formatDateTime(transaction.createdAt)}\n'
                      'Not: ${transaction.note}',
                    ),
                    trailing: Text(
                      transactionAmountText(transaction),
                      style: TextStyle(
                        color: color,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
                    ),
                  ),
                );
              }),
            ],
          );
        },
      ),
    );
  }
}
