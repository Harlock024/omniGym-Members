import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/branch.dart';

class BranchRepository {
  BranchRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String tenantId) =>
      _db.collection('tenants').doc(tenantId).collection('branches');

  Stream<List<Branch>> watchAll(String tenantId) {
    return _col(tenantId).snapshots().map(
          (snap) => snap.docs.map(Branch.fromFirestore).toList(),
        );
  }

  Future<Branch?> get(String tenantId, String branchId) async {
    final snap = await _col(tenantId).doc(branchId).get();
    return snap.exists ? Branch.fromFirestore(snap) : null;
  }

  Stream<List<Map<String, dynamic>>> watchMemberCheckIns(
    String tenantId,
    String branchId,
    String memberId, {
    int limit = 30,
  }) {
    return _col(tenantId)
        .doc(branchId)
        .collection('check_ins')
        .where('member_id', isEqualTo: memberId)
        .orderBy('timestamp', descending: true)
        .limit(limit)
        .snapshots()
        .map((snap) =>
            snap.docs.map((d) => {...d.data(), 'id': d.id}).toList());
  }
}
