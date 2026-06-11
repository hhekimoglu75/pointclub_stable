import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/point_rule.dart';

class PointRuleService {
  static final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  static CollectionReference<Map<String, dynamic>>
      get _collection {
    return _firestore.collection('point_rules');
  }

  static Future<void> addRule(
    PointRule rule,
  ) async {
    await _collection.doc(rule.id).set(
          rule.toJson(),
        );
  }

  static Future<void> updateRule(
    PointRule rule,
  ) async {
    await _collection.doc(rule.id).update(
          rule.toJson(),
        );
  }

  static Future<void> deleteRule(
    String ruleId,
  ) async {
    await _collection.doc(ruleId).delete();
  }

  static Stream<List<PointRule>>
      watchRulesByBusiness(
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
        final rules = snapshot.docs
            .map(
              (doc) => PointRule.fromJson(
                doc.data(),
              ),
            )
            .toList();

        rules.sort(
          (a, b) =>
              a.minAmount.compareTo(
            b.minAmount,
          ),
        );

        return rules;
      },
    );
  }

  static Future<List<PointRule>>
      getRulesOnce(
    String businessId,
  ) async {
    final snapshot = await _collection
        .where(
          'businessId',
          isEqualTo: businessId,
        )
        .get();

    final rules = snapshot.docs
        .map(
          (doc) => PointRule.fromJson(
            doc.data(),
          ),
        )
        .toList();

    rules.sort(
      (a, b) =>
          a.minAmount.compareTo(
        b.minAmount,
      ),
    );

    return rules;
  }

  static Future<double>
      calculatePointPercent(
    String businessId,
    double amount,
  ) async {
    final rules =
        await getRulesOnce(
      businessId,
    );

    for (final rule in rules) {
      if (amount >= rule.minAmount &&
          amount <= rule.maxAmount &&
          rule.isActive) {
        return rule.pointPercent;
      }
    }

    return 0;
  }
}