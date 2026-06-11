import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/payment.dart';

class PaymentService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> get _paymentsCollection {
    return _firestore.collection('payments');
  }

  static Future<void> addPayment(Payment payment) async {
    await _paymentsCollection.doc(payment.id).set(payment.toJson());
  }

  static Future<void> deletePayment(String paymentId) async {
    await _paymentsCollection.doc(paymentId).delete();
  }

  static Stream<List<Payment>> watchAllPayments() {
    return _paymentsCollection.snapshots().map((snapshot) {
      final payments = snapshot.docs
          .map((doc) => Payment.fromJson(doc.data()))
          .toList();

      payments.sort((a, b) => b.paymentDate.compareTo(a.paymentDate));

      return payments;
    });
  }

  static Stream<List<Payment>> watchPaymentsByBusiness(String businessId) {
    return _paymentsCollection
        .where('businessId', isEqualTo: businessId)
        .snapshots()
        .map((snapshot) {
      final payments = snapshot.docs
          .map((doc) => Payment.fromJson(doc.data()))
          .toList();

      payments.sort((a, b) => b.paymentDate.compareTo(a.paymentDate));

      return payments;
    });
  }

  static Future<List<Payment>> getAllPaymentsOnce() async {
    final snapshot = await _paymentsCollection.get();

    final payments = snapshot.docs
        .map((doc) => Payment.fromJson(doc.data()))
        .toList();

    payments.sort((a, b) => b.paymentDate.compareTo(a.paymentDate));

    return payments;
  }
}