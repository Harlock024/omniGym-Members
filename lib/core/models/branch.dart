import 'package:cloud_firestore/cloud_firestore.dart';

class Branch {
  final String id;
  final String tenantId;
  final String name;
  final bool isActive;
  final String? managerId;
  final BranchAddress? address;
  final BranchLocation? location;

  const Branch({
    required this.id,
    required this.tenantId,
    required this.name,
    required this.isActive,
    this.managerId,
    this.address,
    this.location,
  });

  factory Branch.fromFirestore(DocumentSnapshot snap) {
    final data = (snap.data() as Map<String, dynamic>?) ?? const {};
    return Branch(
      id: snap.id,
      tenantId: data['tenant_id'] as String? ?? '',
      name: data['name'] as String? ?? '',
      isActive: data['is_active'] as bool? ?? true,
      managerId: data['manager_id'] as String?,
      address: data['address'] is Map
          ? BranchAddress.fromMap((data['address'] as Map).cast<String, dynamic>())
          : null,
      location: data['location'] is Map
          ? BranchLocation.fromMap(
              (data['location'] as Map).cast<String, dynamic>())
          : null,
    );
  }
}

class BranchLocation {
  final double latitude;
  final double longitude;
  final int radiusMeters;

  const BranchLocation({
    required this.latitude,
    required this.longitude,
    this.radiusMeters = 100,
  });

  factory BranchLocation.fromMap(Map<String, dynamic> data) {
    return BranchLocation(
      latitude: (data['latitude'] as num?)?.toDouble() ?? 0,
      longitude: (data['longitude'] as num?)?.toDouble() ?? 0,
      radiusMeters: (data['radius_meters'] as num?)?.toInt() ?? 100,
    );
  }
}

class BranchAddress {
  final String street;
  final String city;
  final String state;
  final String postalCode;
  final String? colonia;
  final String? municipality;
  final String country;

  const BranchAddress({
    required this.street,
    required this.city,
    required this.state,
    required this.postalCode,
    this.colonia,
    this.municipality,
    this.country = 'MX',
  });

  factory BranchAddress.fromMap(Map<String, dynamic> data) {
    return BranchAddress(
      street: data['street'] as String? ?? '',
      city: data['city'] as String? ?? '',
      state: data['state'] as String? ?? '',
      postalCode: data['postal_code'] as String? ?? '',
      colonia: data['colonia'] as String?,
      municipality: data['municipality'] as String?,
      country: data['country'] as String? ?? 'MX',
    );
  }
}
