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

  /// El método puede no venir en el documento (el staff app no siempre lo
  /// escribe); en ese caso queda `null` y la UI muestra un icono neutro.
  final CheckInMethod? method;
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
      method: _parseMethod(data['method']),
      result: _parseResult(data['result']),
      // serverTimestamp may still be null on a freshly written doc.
      timestamp: (data['timestamp'] as Timestamp?)?.toDate() ?? DateTime.now(),
      denialReason: data['denial_reason'] as String?,
    );
  }

  /// Tolerante a string (`"gps"`), entero (índice del enum) o ausencia (`null`).
  static CheckInMethod? _parseMethod(dynamic raw) {
    if (raw == null) return null;
    if (raw is int && raw >= 0 && raw < CheckInMethod.values.length) {
      return CheckInMethod.values[raw];
    }
    final s = raw.toString().toLowerCase();
    for (final m in CheckInMethod.values) {
      if (m.name == s) return m;
    }
    return null;
  }

  /// Si el documento existe pero no trae `result`, es un acceso concedido
  /// (la presencia del registro = el socio entró). Solo se marca denegado
  /// cuando el campo lo dice explícitamente.
  static CheckInResult _parseResult(dynamic raw) {
    if (raw == null) return CheckInResult.granted;
    if (raw is bool) {
      return raw ? CheckInResult.granted : CheckInResult.denied;
    }
    if (raw is int && raw >= 0 && raw < CheckInResult.values.length) {
      return CheckInResult.values[raw];
    }
    final s = raw.toString().toLowerCase();
    if (s == 'denied' || s == 'denegado' || s == 'rejected' || s == 'false') {
      return CheckInResult.denied;
    }
    return CheckInResult.granted;
  }
}
