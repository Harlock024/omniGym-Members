import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../app/app_theme.dart';
import '../../core/models/branch.dart';
import '../../core/models/member.dart';
import '../../core/providers/providers.dart';

class MemberQrScreen extends ConsumerWidget {
  const MemberQrScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final memberAsync = ref.watch(currentMemberProvider);

    return Scaffold(
      backgroundColor: OmniGymColors.background,
      extendBodyBehindAppBar: true,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        foregroundColor: OmniGymColors.textPrimary,
        elevation: 0,
      ),
      body: memberAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(
          child: Text(
            'No pudimos cargar tu código.',
            style: TextStyle(color: OmniGymColors.textSecondary),
          ),
        ),
        data: (member) {
          if (member == null) {
            return const Center(
              child: Text(
                'No encontramos tu membresía.',
                style: TextStyle(color: OmniGymColors.textSecondary),
              ),
            );
          }
          return _QrBody(member: member);
        },
      ),
    );
  }
}

class _QrBody extends ConsumerWidget {
  const _QrBody({required this.member});

  final Member member;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final branchesAsync = ref.watch(branchesProvider(member.tenantId));

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: QrImageView(
                data: member.qrToken,
                size: 240,
                backgroundColor: Colors.white,
              ),
            ),
            const SizedBox(height: 24),
            Text(
              member.name,
              style: const TextStyle(
                color: OmniGymColors.textPrimary,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Muestra este código en recepción',
              style: TextStyle(color: OmniGymColors.textSecondary),
            ),
            const SizedBox(height: 16),
            _AllowedBranches(
              member: member,
              branches: branchesAsync.valueOrNull,
            ),
          ],
        ),
      ),
    );
  }
}

class _AllowedBranches extends StatelessWidget {
  const _AllowedBranches({required this.member, required this.branches});

  final Member member;
  final List<Branch>? branches;

  @override
  Widget build(BuildContext context) {
    if (branches == null) return const SizedBox.shrink();
    final byId = {for (final b in branches!) b.id: b.name};
    final names = member.allowedBranches
        .map((id) => byId[id])
        .whereType<String>()
        .toList();
    if (names.isEmpty) return const SizedBox.shrink();
    return Text(
      'Válido para: ${names.join(', ')}',
      textAlign: TextAlign.center,
      style: const TextStyle(
        color: OmniGymColors.textSecondary,
        fontSize: 12,
      ),
    );
  }
}
