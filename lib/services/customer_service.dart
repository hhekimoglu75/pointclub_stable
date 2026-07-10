import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/customer.dart';

class CustomerService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> get _customersCollection {
    return _firestore.collection('customers');
  }

  static Future<void> addCustomer(Customer customer, String businessId) async {
    final data = customer.toJson();
    data['businessId'] = businessId;

    await _customersCollection.doc(customer.id).set(data);
  }

  static Future<void> updateCustomer(
    Customer customer,
    String businessId,
  ) async {
    final data = customer.toJson();
    data['businessId'] = businessId;

    await _customersCollection.doc(customer.id).update(data);
  }

  static Future<void> deleteCustomer(String customerId) async {
    await _customersCollection.doc(customerId).delete();
  }

  static Future<Customer?> findByEmail(String email) async {
    final snapshot = await _customersCollection
        .where('email', isEqualTo: email.toLowerCase())
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      return null;
    }

    return Customer.fromJson(snapshot.docs.first.data());
  }

  static Future<Customer?> findByPhone(String phone) async {
    final snapshot = await _customersCollection
        .where('phone', isEqualTo: phone)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      return null;
    }

    return Customer.fromJson(snapshot.docs.first.data());
  }

  static Stream<Customer?> watchCustomerById(String customerId) {
    return _customersCollection.doc(customerId).snapshots().map((doc) {
      if (!doc.exists || doc.data() == null) {
        return null;
      }

      return Customer.fromJson(doc.data()!);
    });
  }

  static Stream<List<Customer>> watchCustomersByBusiness(String businessId) {
    return _customersCollection
        .where('businessId', isEqualTo: businessId)
        .snapshots()
        .map((snapshot) {
          final customers = snapshot.docs
              .map((doc) => Customer.fromJson(doc.data()))
              .toList();

          customers.sort((a, b) => a.fullName.compareTo(b.fullName));

          return customers;
        });
  }

  static Future<List<Customer>> getCustomersByBusinessOnce(
    String businessId,
  ) async {
    final snapshot = await _customersCollection
        .where('businessId', isEqualTo: businessId)
        .get();

    final customers = snapshot.docs
        .map((doc) => Customer.fromJson(doc.data()))
        .toList();

    customers.sort((a, b) => a.fullName.compareTo(b.fullName));

    return customers;
  }
}
