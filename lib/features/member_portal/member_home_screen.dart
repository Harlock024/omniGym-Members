import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_theme.dart';
import '../../core/models/member.dart';
import '../../core/models/membership_plan.dart';
import '../../core/models/tenant.dart';
import '../../core/providers/providers.dart';
import '../../core/utils/date_format.dart';
import 'member_drawer.dart';

class MemberHomeScreen extends ConsumerWidget {
  const MemberHomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memberAsync = ref.watch(currentMemberProvider);
    final tenant = ref.watch(activeTenantProvider).valueOrNull;

    return Scaffold(
      drawer: const MemberDrawer(),
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          children: [
            _TenantLogo(tenant: tenant),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                tenant?.name ?? 'OmniGym',
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Cerrar sesión',
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              if (context.mounted) context.go('/login');
            },
          ),
        ],
      ),
      body: memberAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => _ErrorRetry(
          onRetry: () => ref.invalidate(currentMemberProvider),
        ),
        data: (member) {
          if (member == null) {
            return const _ErrorRetry.message(
              'No encontramos tu membresía.',
            );
          }
          return Center(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 480),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _MembershipCard(member: member),
                    const SizedBox(height: 24),
                    _ActionButtons(member: member),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TenantLogo extends StatelessWidget {
  const _TenantLogo({required this.tenant});

  final Tenant? tenant;

  @override
  Widget build(BuildContext context) {
    final logoUrl = tenant?.settings.logoUrl;
    if (logoUrl != null && logoUrl.isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(8),
        child: Image.network(
          logoUrl,
          width: 32,
          height: 32,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const Icon(Icons.fitness_center),
        ),
      );
    }
    return const Icon(Icons.fitness_center, color: OmniGymColors.primary);
  }
}

class _MembershipCard extends ConsumerWidget {
  const _MembershipCard({required this.member});

  final Member member;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            _MemberAvatar(member: member),
            const SizedBox(height: 16),
            Text(
              member.name,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: OmniGymColors.textPrimary,
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            _PlanLabel(member: member),
            const SizedBox(height: 16),
            _ExpirationLabel(expiration: member.expirationDate),
            const SizedBox(height: 16),
            _StatusChip(status: member.accessStatus),
          ],
        ),
      ),
    );
  }
}

class _MemberAvatar extends StatelessWidget {
  const _MemberAvatar({required this.member});

  final Member member;

  String get _initials {
    final parts =
        member.name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = parts.take(2).map((p) => p[0].toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }

  @override
  Widget build(BuildContext context) {
    final photoUrl = member.photoUrl;
    return CircleAvatar(
      radius: 44,
      backgroundColor: OmniGymColors.primary.withValues(alpha: 0.2),
      backgroundImage: (photoUrl != null && photoUrl.isNotEmpty)
          ? NetworkImage(photoUrl)
          : null,
      child: (photoUrl == null || photoUrl.isEmpty)
          ? Text(
              _initials,
              style: const TextStyle(
                color: OmniGymColors.textPrimary,
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            )
          : null,
    );
  }
}

class _PlanLabel extends ConsumerWidget {
  const _PlanLabel({required this.member});

  final Member member;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (member.planId == null) {
      return const Text(
        'Sin plan asignado',
        style: TextStyle(color: OmniGymColors.textSecondary),
      );
    }
    return FutureBuilder<MembershipPlan?>(
      future: ref
          .read(planRepositoryProvider)
          .get(member.tenantId, member.planId!),
      builder: (context, snapshot) {
        final name = snapshot.data?.name ?? '…';
        return Text(
          name,
          style: const TextStyle(
            color: OmniGymColors.textPrimary,
            fontSize: 16,
            fontWeight: FontWeight.w500,
          ),
        );
      },
    );
  }
}

class _ExpirationLabel extends StatelessWidget {
  const _ExpirationLabel({required this.expiration});

  final DateTime expiration;

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final daysLeft = expiration.difference(now).inDays;
    final Color color;
    if (expiration.isBefore(now)) {
      color = OmniGymColors.errorRed;
    } else if (daysLeft <= 7) {
      color = OmniGymColors.warning;
    } else {
      color = OmniGymColors.success;
    }
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(Icons.event, size: 18, color: color),
        const SizedBox(width: 6),
        Text(
          'Vence ${fmtDate(expiration)}',
          style: TextStyle(color: color, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.status});

  final AccessStatus status;

  @override
  Widget build(BuildContext context) {
    final active = status == AccessStatus.active;
    final color = active ? OmniGymColors.success : OmniGymColors.errorRed;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        active ? 'Activo' : 'Suspendido',
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _ActionButtons extends StatelessWidget {
  const _ActionButtons({required this.member});

  final Member member;

  @override
  Widget build(BuildContext context) {
    final checkInBlocked =
        member.accessStatus == AccessStatus.suspended || member.isExpired;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ElevatedButton.icon(
          icon: const Icon(Icons.qr_code_2),
          label: const Text('Mostrar QR'),
          onPressed: () => context.go('/member/home/qr'),
        ),
        const SizedBox(height: 14),
        ElevatedButton.icon(
          icon: const Icon(Icons.location_on),
          label: const Text('Check-in GPS'),
          onPressed:
              checkInBlocked ? null : () => context.go('/member/home/checkin'),
        ),
        if (checkInBlocked)
          Padding(
            padding: const EdgeInsets.only(top: 6),
            child: Text(
              member.accessStatus == AccessStatus.suspended
                  ? 'Membresía suspendida'
                  : 'Membresía vencida',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: OmniGymColors.errorRed,
                fontSize: 13,
              ),
            ),
          ),
        const SizedBox(height: 14),
        ElevatedButton.icon(
          icon: const Icon(Icons.history),
          label: const Text('Mis accesos'),
          onPressed: () => context.go('/member/home/history'),
        ),
      ],
    );
  }
}

class _ErrorRetry extends StatelessWidget {
  const _ErrorRetry({required this.onRetry}) : message = null;
  const _ErrorRetry.message(this.message) : onRetry = null;

  final VoidCallback? onRetry;
  final String? message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline,
                size: 48, color: OmniGymColors.errorRed),
            const SizedBox(height: 12),
            Text(
              message ?? 'No pudimos cargar tu membresía.',
              textAlign: TextAlign.center,
              style: const TextStyle(color: OmniGymColors.textSecondary),
            ),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: onRetry,
                child: const Text('Reintentar'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
