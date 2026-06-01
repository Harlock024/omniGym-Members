import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_theme.dart';
import '../../core/models/branch.dart';
import '../../core/models/check_in.dart';
import '../../core/models/member.dart';
import '../../core/providers/providers.dart';

enum _CheckInState { idle, loading, success, error, permissionDenied }

class MemberCheckInScreen extends ConsumerStatefulWidget {
  const MemberCheckInScreen({super.key});

  @override
  ConsumerState<MemberCheckInScreen> createState() =>
      _MemberCheckInScreenState();
}

class _MemberCheckInScreenState extends ConsumerState<MemberCheckInScreen>
    with SingleTickerProviderStateMixin {
  _CheckInState _state = _CheckInState.idle;
  String _message = '';
  String? _branchName;
  late final AnimationController _bgController;

  @override
  void initState() {
    super.initState();
    _bgController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 6),
    )..repeat(reverse: true);
    WidgetsBinding.instance.addPostFrameCallback((_) => _run());
  }

  @override
  void dispose() {
    _bgController.dispose();
    super.dispose();
  }

  void _set(_CheckInState state, {String message = '', String? branchName}) {
    if (!mounted) return;
    setState(() {
      _state = state;
      _message = message;
      _branchName = branchName;
    });
  }

  Future<void> _run() async {
    _set(_CheckInState.loading);

    final Member? member;
    try {
      member = await ref.read(currentMemberProvider.future);
    } catch (_) {
      _set(_CheckInState.error, message: 'No pudimos cargar tu membresía.');
      return;
    }
    if (member == null) {
      _set(_CheckInState.error, message: 'No encontramos tu membresía.');
      return;
    }

    if (member.accessStatus == AccessStatus.suspended) {
      _set(_CheckInState.error, message: 'Tu membresía está suspendida.');
      return;
    }
    if (member.isExpired) {
      _set(_CheckInState.error, message: 'Tu membresía está vencida.');
      return;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      _set(_CheckInState.permissionDenied);
      return;
    }

    final Position position;
    try {
      position = await Geolocator.getCurrentPosition(
        locationSettings:
            const LocationSettings(accuracy: LocationAccuracy.high),
      );
    } catch (_) {
      _set(_CheckInState.error,
          message: 'No pudimos obtener tu ubicación.');
      return;
    }

    final repo = ref.read(branchRepositoryProvider);
    Branch? matchedBranch;
    double? nearestDistance;
    var anyLocationConfigured = false;

    for (final branchId in member.allowedBranches) {
      final branch = await repo.get(member.tenantId, branchId);
      final location = branch?.location;
      if (branch == null || location == null) continue;
      anyLocationConfigured = true;

      final distance = Geolocator.distanceBetween(
        position.latitude,
        position.longitude,
        location.latitude,
        location.longitude,
      );
      if (nearestDistance == null || distance < nearestDistance) {
        nearestDistance = distance;
      }
      if (distance <= location.radiusMeters) {
        matchedBranch = branch;
        break;
      }
    }

    if (matchedBranch != null) {
      await ref.read(memberRepositoryProvider).logCheckIn(
        tenantId: member.tenantId,
        branchId: matchedBranch.id,
        checkInData: {
          'member_id': member.id,
          'member_name': member.name,
          'tenant_id': member.tenantId,
          'branch_id': matchedBranch.id,
          'method': CheckInMethod.gps.name,
          'result': CheckInResult.granted.name,
          'latitude': position.latitude,
          'longitude': position.longitude,
        },
      );
      HapticFeedback.lightImpact();
      _set(_CheckInState.success, branchName: matchedBranch.name);
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) context.go('/member/home');
      });
      return;
    }

    if (!anyLocationConfigured) {
      _set(_CheckInState.error,
          message: 'Check-in GPS no disponible en tu sucursal.');
      return;
    }

    _set(
      _CheckInState.error,
      message:
          'Estás a ${nearestDistance!.round()}m de la sucursal más cercana.',
    );
  }

  Color get _bgColor => switch (_state) {
        _CheckInState.success => const Color(0xFF0A2A1A),
        _CheckInState.error => const Color(0xFF2A0A0A),
        _ => OmniGymColors.background,
      };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AnimatedBuilder(
        animation: _bgController,
        builder: (context, child) {
          return DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  _bgColor,
                  Color.lerp(_bgColor, Colors.black, _bgController.value)!,
                ],
              ),
            ),
            child: child,
          );
        },
        child: SafeArea(
          child: Stack(
            children: [
              Align(
                alignment: Alignment.topLeft,
                child: IconButton(
                  icon: const Icon(Icons.close,
                      color: OmniGymColors.textPrimary),
                  onPressed: () => context.go('/member/home'),
                ),
              ),
              Center(
                child: Padding(
                  padding: const EdgeInsets.all(32),
                  child: _buildContent(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    switch (_state) {
      case _CheckInState.idle:
      case _CheckInState.loading:
        return const Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 24),
            Text(
              'Verificando ubicación...',
              style: TextStyle(color: OmniGymColors.textPrimary, fontSize: 18),
            ),
          ],
        );
      case _CheckInState.success:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.check_circle,
                color: OmniGymColors.success, size: 96),
            const SizedBox(height: 24),
            const Text(
              '¡Check-in registrado!',
              style: TextStyle(
                color: OmniGymColors.textPrimary,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (_branchName != null) ...[
              const SizedBox(height: 8),
              Text(
                _branchName!,
                style: const TextStyle(color: OmniGymColors.textSecondary),
              ),
            ],
          ],
        );
      case _CheckInState.error:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cancel,
                color: OmniGymColors.errorRed, size: 96),
            const SizedBox(height: 24),
            Text(
              _message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: OmniGymColors.textPrimary,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 24),
            OutlinedButton(
              onPressed: _run,
              child: const Text('Reintentar'),
            ),
          ],
        );
      case _CheckInState.permissionDenied:
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.location_off,
                color: OmniGymColors.warning, size: 96),
            const SizedBox(height: 24),
            const Text(
              'Necesitamos acceso a tu ubicación para el check-in GPS.',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: OmniGymColors.textPrimary,
                fontSize: 18,
              ),
            ),
            const SizedBox(height: 24),
            ElevatedButton(
              onPressed: () => Geolocator.openLocationSettings(),
              child: const Text('Abrir configuración'),
            ),
          ],
        );
    }
  }
}
