import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/providers/providers.dart';
import '../features/auth/login_screen.dart';
import '../features/member_portal/member_checkin_screen.dart';
import '../features/member_portal/member_history_screen.dart';
import '../features/member_portal/member_home_screen.dart';
import '../features/member_portal/member_profile_screen.dart';
import '../features/member_portal/member_qr_screen.dart';

String homeForRole(String? role) {
  return switch (role) {
    'superuser' => '/superadmin',
    'owner' => '/dashboard/owner',
    'staff' => '/dashboard/manager',
    'member' => '/member/home',
    _ => '/login',
  };
}

final routerProvider = Provider<GoRouter>((ref) {
  final authNotifier = ValueNotifier<AsyncValue<User?>>(const AsyncLoading());
  ref.listen(authStateProvider, (_, next) => authNotifier.value = next,
      fireImmediately: true);
  ref.onDispose(authNotifier.dispose);

  return GoRouter(
    initialLocation: '/member/home',
    refreshListenable: authNotifier,
    redirect: (context, state) {
      final loggedIn = ref.read(authStateProvider).valueOrNull != null;
      final atLogin = state.matchedLocation == '/login';
      if (!loggedIn) return atLogin ? null : '/login';
      if (atLogin) return '/member/home';
      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, _) => const LoginScreen(),
      ),
      GoRoute(
        path: '/member/home',
        builder: (context, _) => const MemberHomeScreen(),
        redirect: (context, state) {
          if (ref.read(authStateProvider).valueOrNull == null) return '/login';
          return null;
        },
        // Rutas hijas: la jerarquía de la URL (p.ej. /member/home/profile)
        // codifica la pila [Inicio, Perfil], así "atrás" siempre regresa a
        // Inicio aunque el router refresque por el cambio de authState.
        routes: [
          GoRoute(
            path: 'profile',
            builder: (context, _) => const MemberProfileScreen(),
          ),
          GoRoute(
            path: 'qr',
            builder: (context, _) => const MemberQrScreen(),
          ),
          GoRoute(
            path: 'checkin',
            builder: (context, _) => const MemberCheckInScreen(),
          ),
          GoRoute(
            path: 'history',
            builder: (context, _) => const MemberHistoryScreen(),
          ),
        ],
      ),
    ],
  );
});
