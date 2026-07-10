import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/staff_user.dart';
import 'password_hash_service.dart';

class StaffUserService {
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>> get _collection {
    return _firestore.collection('staff_users');
  }

  static Future<void> addStaffUser(StaffUser staffUser) async {
    await _collection.doc(staffUser.id).set(staffUser.toJson());
  }

  static Future<void> updateStaffUser(StaffUser staffUser) async {
    await _collection.doc(staffUser.id).update(staffUser.toJson());
  }

  static Future<void> deleteStaffUser(String staffUserId) async {
    await _collection.doc(staffUserId).delete();
  }

  static Stream<List<StaffUser>> watchByBusiness(String businessId) {
    return _collection
        .where('businessId', isEqualTo: businessId)
        .snapshots()
        .map((snapshot) {
          final users = snapshot.docs
              .map((doc) => StaffUser.fromJson(doc.data()))
              .toList();

          users.sort((a, b) => a.fullName.compareTo(b.fullName));
          return users;
        });
  }

  static Future<StaffUser?> findByEmailAndPassword({
    required String email,
    required String password,
  }) async {
    final snapshot = await _collection
        .where('email', isEqualTo: email.toLowerCase())
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) return null;

    final doc = snapshot.docs.first;
    final user = StaffUser.fromJson(doc.data());
    if (!user.isActive) return null;

    if (!PasswordHashService.verify(password, user.password)) {
      return null;
    }

    if (!PasswordHashService.isHashed(user.password)) {
      await _collection.doc(user.id).update({
        'password': PasswordHashService.hash(password),
      });
    }

    return user;
  }
}
