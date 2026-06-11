import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/campaign_product.dart';

class CampaignProductService {
  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>>
      get _collection {
    return _firestore.collection('campaign_products');
  }

  static Future<void> addProduct(
    CampaignProduct product,
  ) async {
    await _collection.doc(product.id).set(
          product.toJson(),
        );
  }

  static Future<void> updateProduct(
    CampaignProduct product,
  ) async {
    await _collection.doc(product.id).update(
          product.toJson(),
        );
  }

  static Future<void> deleteProduct(
    String productId,
  ) async {
    await _collection.doc(productId).delete();
  }

  static Stream<List<CampaignProduct>>
      watchProductsByBusiness(
    String businessId,
  ) {
    return _collection
        .where(
          'businessId',
          isEqualTo: businessId,
        )
        .snapshots()
        .map(
      (snapshot) {
        final products = snapshot.docs
            .map(
              (doc) =>
                  CampaignProduct.fromJson(
                doc.data(),
              ),
            )
            .toList();

        products.sort(
          (a, b) =>
              a.name.compareTo(
            b.name,
          ),
        );

        return products;
      },
    );
  }

  static Future<List<CampaignProduct>>
      getProductsOnce(
    String businessId,
  ) async {
    final snapshot = await _collection
        .where(
          'businessId',
          isEqualTo: businessId,
        )
        .get();

    final products = snapshot.docs
        .map(
          (doc) =>
              CampaignProduct.fromJson(
            doc.data(),
          ),
        )
        .toList();

    products.sort(
      (a, b) =>
          a.name.compareTo(
        b.name,
      ),
    );

    return products;
  }
}