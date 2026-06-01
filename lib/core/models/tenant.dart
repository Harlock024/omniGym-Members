import 'package:cloud_firestore/cloud_firestore.dart';

class TenantSettings {
  final String? logoUrl;
  final String primaryColor;

  const TenantSettings({
    this.logoUrl,
    this.primaryColor = '#2563EB',
  });

  factory TenantSettings.fromMap(Map<String, dynamic> data) {
    return TenantSettings(
      logoUrl: data['logo_url'] as String?,
      primaryColor: data['primary_color'] as String? ?? '#2563EB',
    );
  }
}

class Tenant {
  final String id;
  final String slug;
  final String name;
  final TenantSettings settings;

  const Tenant({
    required this.id,
    required this.slug,
    required this.name,
    required this.settings,
  });

  factory Tenant.fromFirestore(DocumentSnapshot snap) {
    final data = (snap.data() as Map<String, dynamic>?) ?? const {};
    return Tenant(
      id: snap.id,
      slug: data['slug'] as String? ?? '',
      name: data['name'] as String? ?? '',
      settings: data['settings'] is Map
          ? TenantSettings.fromMap(
              (data['settings'] as Map).cast<String, dynamic>())
          : const TenantSettings(),
    );
  }
}
