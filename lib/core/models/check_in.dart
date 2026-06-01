import 'package:cloud_firestore/cloud_firestore.dart';

enum CheckInMethod { qr, gps, manual }

enum CheckInResult { granted, denied }

class CheckIn {
  final String id;
  final String tenantId;
  final String branchId;
  final String memberId;
  final CheckInMethod method;
  final CheckInResult result;
  final DateTime timestamp;
  final String? denialReason;
  final double? latitude;
  final double? longitude;

  const CheckIn({
    required this.id,
    required this.tenantId,
    required this.branchId,
    required this.memberId,
    required this.method,
    required this.result,
    required this.timestamp,
    this.denialReason,
    this.latitude,
    this.longitude,
  });
}

/// View model used by the member history screen, parsed from the raw
/// Firestore check-in map (snake_case keys).
class CheckInEntry {
  final String id;
  final String branchId;
  final CheckInMethod method;
  final CheckInResult result;
  final DateTime timestamp;
  final String? denialReason;

  const CheckInEntry({
    required this.id,
    required this.branchId,
    required this.method,
    required this.result,
    required this.timestamp,
    this.denialReason,
  });

  factory CheckInEntry.fromMap(Map<String, dynamic> data) {
    return CheckInEntry(
      id: data['id'] as String? ?? '',
      branchId: data['branch_id'] as String? ?? '',
      method: CheckInMethod.values.firstWhere(
        (e) => e.name == data['method'],
        orElse: () => CheckInMethod.manual,
      ),
      result: CheckInResult.values.firstWhere(
        (e) => e.name == data['result'],
        orElse: () => CheckInResult.denied,
      ),
      // serverTimestamp may still be null on a freshly written doc.
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      denialReason: data['denial_reason'] as String?,
    );
  }
}
