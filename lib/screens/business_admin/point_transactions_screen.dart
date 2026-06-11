import 'package:flutter/material.dart';
import '../../models/business.dart';
import '../../models/point_transaction.dart';
import '../../services/point_transaction_service.dart';

class PointTransactionsScreen extends StatelessWidget {
  final Business business;

  const PointTransactionsScreen({
    super.key,
    required this.business,
  });

  String formatDateTime(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}.'
        '${date.month.toString().padLeft(2, '0')}.'
        '${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('Puan Hareketleri'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<PointTransaction>>(
        stream: PointTransactionService.watchByBusiness(business.id),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Puan hareketleri yüklenemedi'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final transactions = snapshot.data!;

          if (transactions.isEmpty) {
            return const Center(
              child: Text(
                'Henüz puan hareketi yok',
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
                    const Icon(Icons.receipt_long, color: Colors.white, size: 42),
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
                      'Müşterilere verilen puan işlemleri',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),

              ...transactions.map(
                (transaction) => Card(
                  margin: const EdgeInsets.only(bottom: 14),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(18),
                    leading: const CircleAvatar(
                      backgroundColor: Colors.green,
                      child: Icon(Icons.stars, color: Colors.white),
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
                      '+${transaction.earnedPoints}',
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                        fontSize: 20,
                      ),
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