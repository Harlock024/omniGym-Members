import 'package:cloud_firestore/cloud_firestore.dart';

enum AccessStatus { active, suspended }

class Member {
  final String id;
  final String tenantId;
  final String name;
  final String email;
  final String qrToken;
  final AccessStatus accessStatus;
  final List<String> allowedBranches;
  final DateTime expirationDate;
  final String? photoUrl;
  final String? phone;
  final String? planId;
  final DateTime? createdAt;

  const Member({
    required this.id,
    required this.tenantId,
    required this.name,
    required this.email,
    required this.qrToken,
    required this.accessStatus,
    required this.allowedBranches,
    required this.expirationDate,
    this.photoUrl,
    this.phone,
    this.planId,
    this.createdAt,
  });

  factory Member.fromFirestore(DocumentSnapshot snap) {
    final data = (snap.data() as Map<String, dynamic>?) ?? const {};
    return Member(
      id: snap.id,
      tenantId: data['tenant_id'] as String? ?? '',
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      qrToken: data['qr_token'] as String? ?? '',
      accessStatus: AccessStatus.values.firstWhere(
        (e) => e.name == data['access_status'],
        orElse: () => AccessStatus.active,
      ),
      allowedBranches:
          (data['allowed_branches'] as List?)?.cast<String>() ?? const [],
      expirationDate:
          (data['expiration_date'] as Timestamp?)?.toDate() ?? DateTime.now(),
      photoUrl: data['photo_url'] as String?,
      phone: data['phone'] as String?,
      planId: data['plan_id'] as String?,
      createdAt: (data['created_at'] as Timestamp?)?.toDate(),
    );
  }

  bool get isExpired => expirationDate.isBefore(DateTime.now());
}
