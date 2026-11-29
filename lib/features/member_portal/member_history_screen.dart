import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/app_theme.dart';
import '../../core/models/branch.dart';
import '../../core/models/check_in.dart';
import '../../core/providers/providers.dart';
import '../../core/utils/date_format.dart';

class MemberHistoryScreen extends ConsumerWidget {
  const MemberHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final checkInsAsync = ref.watch(memberCheckInsProvider);
    final member = ref.watch(currentMemberProvider).valueOrNull;
    final branches = member == null
        ? const <Branch>[]
        : ref.watch(branchesProvider(member.tenantId)).valueOrNull ??
            const <Branch>[];
    final branchNames = {for (final b in branches) b.id: b.name};

    return Scaffold(
      appBar: AppBar(title: const Text('Mis accesos')),
      body: checkInsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(
          child: Text(
            'No pudimos cargar tu historial.',
            style: TextStyle(color: OmniGymColors.textSecondary),
          ),
        ),
        data: (entries) {
          if (entries.isEmpty) return const _EmptyState();
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: entries.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, index) {
              final entry = entries[index];
              return _CheckInTile(
                entry: entry,
                branchName: branchNames[entry.branchId] ?? 'Sucursal',
              );
            },
          );
        },
      ),
    );
  }
}

class _CheckInTile extends StatelessWidget {
  const _CheckInTile({required this.entry, required this.branchName});

  final CheckInEntry entry;
  final String branchName;

  IconData get _methodIcon => switch (entry.method) {
        CheckInMethod.qr => Icons.qr_code_2,
        CheckInMethod.gps => Icons.location_on,
        CheckInMethod.manual => Icons.edit,
        null => Icons.login,
      };

  @override
  Widget build(BuildContext context) {
    final granted = entry.result == CheckInResult.granted;
    final resultColor =
        granted ? OmniGymColors.success : OmniGymColors.errorRed;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(_methodIcon, color: OmniGymColors.textSecondary),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        branchName,
                        style: const TextStyle(
                          color: OmniGymColors.textPrimary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        fmtDateTime(entry.timestamp),
                        style: const TextStyle(
                          color: OmniGymColors.textSecondary,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                _ResultChip(label: granted ? 'Acceso' : 'Denegado', color: resultColor),
              ],
            ),
            if (entry.denialReason != null) ...[
              const SizedBox(height: 8),
              Text(
                entry.denialReason!,
                style: const TextStyle(
                  color: OmniGymColors.textSecondary,
                  fontSize: 12,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _ResultChip extends StatelessWidget {
  const _ResultChip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
            color: color, fontSize: 12, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.fitness_center,
              size: 56, color: OmniGymColors.textSecondary),
          SizedBox(height: 12),
          Text(
            'Sin accesos registrados',
            style: TextStyle(color: OmniGymColors.textSecondary),
          ),
        ],
      ),
    );
  }
}
