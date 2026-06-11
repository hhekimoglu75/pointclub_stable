import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/business.dart';

class BusinessService {
  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>>
      get _businessesCollection {
    return _firestore.collection('businesses');
  }

  static Future<void> addBusiness(
    Business business,
  ) async {
    await _businessesCollection
        .doc(business.id)
        .set(
          business.toJson(),
        );
  }

  static Future<void> updateBusiness(
    Business business,
  ) async {
    await _businessesCollection
        .doc(business.id)
        .update(
          business.toJson(),
        );
  }

  static Future<void> deleteBusiness(
    String businessId,
  ) async {
    await _businessesCollection
        .doc(businessId)
        .delete();
  }

  static Future<Business?> findByCode(
    String code,
  ) async {
    final snapshot =
        await _businessesCollection
            .where(
              'code',
              isEqualTo: code.toUpperCase(),
            )
            .limit(1)
            .get();

    if (snapshot.docs.isEmpty) {
      return null;
    }

    return Business.fromJson(
      snapshot.docs.first.data(),
    );
  }

  static Future<List<Business>>
      getBusinessesOnce() async {
    final snapshot =
        await _businessesCollection.get();

    final businesses =
        snapshot.docs
            .map(
              (doc) => Business.fromJson(
                doc.data(),
              ),
            )
            .toList();

    businesses.sort(
      (a, b) =>
          a.name.compareTo(
            b.name,
          ),
    );

    return businesses;
  }

  static Stream<List<Business>>
      watchAllBusinesses() {
    return _businessesCollection
        .snapshots()
        .map(
      (snapshot) {
        final businesses =
            snapshot.docs
                .map(
                  (doc) =>
                      Business.fromJson(
                    doc.data(),
                  ),
                )
                .toList();

        businesses.sort(
          (a, b) {
            if (a.isActive ==
                b.isActive) {
              return a.name.compareTo(
                b.name,
              );
            }

            return a.isActive
                ? -1
                : 1;
          },
        );

        return businesses;
      },
    );
  }

  static Stream<List<Business>>
      watchActiveBusinesses() {
    return _businessesCollection
        .where(
          'isActive',
          isEqualTo: true,
        )
        .snapshots()
        .map(
      (snapshot) {
        final businesses =
            snapshot.docs
                .map(
                  (doc) =>
                      Business.fromJson(
                    doc.data(),
                  ),
                )
                .toList();

        businesses.sort(
          (a, b) =>
              a.name.compareTo(
            b.name,
          ),
        );

        return businesses;
      },
    );
  }
}