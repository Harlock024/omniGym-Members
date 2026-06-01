import 'package:cloud_firestore/cloud_firestore.dart';

class MembershipPlan {
  final String id;
  final String tenantId;
  final String name;
  final double price;
  final String currency;
  final int durationDays;
  final String? branchId;
  final bool isActive;

  const MembershipPlan({
    required this.id,
    required this.tenantId,
    required this.name,
    required this.price,
    this.currency = 'MXN',
    required this.durationDays,
    this.branchId,
    this.isActive = true,
  });

  factory MembershipPlan.fromFirestore(DocumentSnapshot snap) {
    final data = (snap.data() as Map<String, dynamic>?) ?? const {};
    return MembershipPlan(
      id: snap.id,
      tenantId: data['tenant_id'] as String? ?? '',
      name: data['name'] as String? ?? '',
      price: (data['price'] as num?)?.toDouble() ?? 0,
      currency: data['currency'] as String? ?? 'MXN',
      durationDays: (data['duration_days'] as num?)?.toInt() ?? 0,
      branchId: data['branch_id'] as String?,
      isActive: data['is_active'] as bool? ?? true,
    );
  }
}
