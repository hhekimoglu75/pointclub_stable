import 'package:flutter/material.dart';

import '../../models/business.dart';
import '../../models/customer_product_counter.dart';
import '../../services/customer_product_counter_service.dart';

class CustomerProductCountersScreen extends StatelessWidget {
  final Business business;

  const CustomerProductCountersScreen({
    super.key,
    required this.business,
  });

  double progressValue(CustomerProductCounter counter) {
    if (counter.targetCount <= 0) return 0;
    final value = counter.currentCount / counter.targetCount;
    return value > 1 ? 1 : value;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F5FF),
      appBar: AppBar(
        title: const Text('Müşteri Ürün Sayaçları'),
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
      ),
      body: StreamBuilder<List<CustomerProductCounter>>(
        stream: CustomerProductCounterService.watchByBusiness(business.id),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('Sayaçlar yüklenemedi'));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final counters = snapshot.data!;

          return ListView(
            padding: const EdgeInsets.all(20),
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
                    Icon(Icons.local_bar, color: Colors.white, size: 42),
                    SizedBox(height: 14),
                    Text(
                      'Ürün Sayaç Takibi',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Örn: 20 Corona içene 1 Corona kampanyası burada takip edilir.',
                      style: TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              if (counters.isEmpty)
                const Text(
                  'Henüz ürün sayacı yok. Önce Ürün Sayacı ekranından müşteriye ürün ekleyin.',
                  style: TextStyle(fontSize: 16, color: Colors.black54),
                )
              else
                ...counters.map(
                  (counter) {
                    final completed = counter.currentCount >= counter.targetCount;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 14),
                      child: Padding(
                        padding: const EdgeInsets.all(18),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                CircleAvatar(
                                  backgroundColor:
                                      completed ? Colors.green : Colors.deepPurple,
                                  child: Icon(
                                    completed ? Icons.check : Icons.local_bar,
                                    color: Colors.white,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        counter.customerName,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 17,
                                        ),
                                      ),
                                      Text(
                                        counter.productName,
                                        style: const TextStyle(
                                          color: Colors.black54,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  '${counter.currentCount} / ${counter.targetCount}',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                    color: completed ? Colors.green : Colors.black87,
                                  ),
                                ),
                              ],
                            ),

                            const SizedBox(height: 14),

                            LinearProgressIndicator(
                              value: progressValue(counter),
                              minHeight: 10,
                              borderRadius: BorderRadius.circular(20),
                            ),

                            const SizedBox(height: 10),

                            Text(
                              completed
                                  ? '🎉 Ödül hakkı kazandı'
                                  : '${counter.targetCount - counter.currentCount} adet kaldı',
                              style: TextStyle(
                                color: completed ? Colors.green : Colors.black54,
                                fontWeight:
                                    completed ? FontWeight.bold : FontWeight.normal,
                              ),
                            ),

                            if (counter.isRedeemed) ...[
                              const SizedBox(height: 8),
                              const Text(
                                'Bu ödül kullanıldı',
                                style: TextStyle(
                                  color: Colors.red,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  },
                ),
            ],
          );
        },
      ),
    );
  }
}