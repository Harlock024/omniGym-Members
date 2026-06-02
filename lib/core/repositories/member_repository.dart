import 'package:cloud_firestore/cloud_firestore.dart';

import '../models/member.dart';

class MemberRepository {
  MemberRepository(this._db);

  final FirebaseFirestore _db;

  CollectionReference<Map<String, dynamic>> _col(String tenantId) =>
      _db.collection('tenants').doc(tenantId).collection('members');

  Future<Member?> getByQrToken(String tenantId, String qrToken) async {
    final snap = await _col(tenantId)
        .where('qr_token', isEqualTo: qrToken)
        .limit(1)
        .get();
    if (snap.docs.isEmpty) return null;
    return Member.fromFirestore(snap.docs.first);
  }

  Future<Member?> get(String tenantId, String memberId) async {
    final snap = await _col(tenantId).doc(memberId).get();
    return snap.exists ? Member.fromFirestore(snap) : null;
  }

  Stream<Member?> watch(String tenantId, String memberId) {
    return _col(tenantId).doc(memberId).snapshots().map(
          (snap) => snap.exists ? Member.fromFirestore(snap) : null,
        );
  }

  /// Actualiza los datos editables por el propio socio (nombre, teléfono, foto).
  Future<void> updateProfile({
    required String tenantId,
    required String memberId,
    required String name,
    String? phone,
    String? photoUrl,
  }) {
    return _col(tenantId).doc(memberId).update({
      'name': name.trim(),
      'phone': phone?.trim().isEmpty ?? true ? null : phone!.trim(),
      'photo_url':
          photoUrl?.trim().isEmpty ?? true ? null : photoUrl!.trim(),
    });
  }

  Future<void> logCheckIn({
    required String tenantId,
    required String branchId,
    required Map<String, dynamic> checkInData,
  }) {
    return _db
        .collection('tenants')
        .doc(tenantId)
        .collection('branches')
        .doc(branchId)
        .collection('check_ins')
        .add({
      ...checkInData,
      'timestamp': FieldValue.serverTimestamp(),
    });
  }
}
