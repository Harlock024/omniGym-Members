import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/membership_plan.dart';

class PlanRepository {
  PlanRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String tenantId) =>
      _db.collection('tenants').doc(tenantId).collection('membership_plans');

  Future<MembershipPlan?> get(String tenantId, String planId) async {
    final snap = await _col(tenantId).doc(planId).get();
    return snap.exists ? MembershipPlan.fromFirestore(snap) : null;
  }
}
