import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../app/app_theme.dart';
import '../../core/models/member.dart';
import '../../core/providers/providers.dart';

class MemberDrawer extends ConsumerWidget {
  const MemberDrawer({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final member = ref.watch(currentMemberProvider).valueOrNull;

    return Drawer(
      backgroundColor: OmniGymColors.surface,
      child: SafeArea(
        child: Column(
          children: [
            _DrawerHeader(member: member),
            const Divider(height: 1),
            _NavTile(
              icon: Icons.home_outlined,
              label: 'Inicio',
              onTap: () {
                // Inicio es la raíz: reinicia la pila para no acumular pantallas.
                Scaffold.of(context).closeDrawer();
                context.go('/member/home');
              },
            ),
            _NavTile(
              icon: Icons.person_outline,
              label: 'Mi perfil',
              onTap: () => _go(context, '/member/home/profile'),
            ),
            _NavTile(
              icon: Icons.qr_code_2,
              label: 'Mi QR',
              onTap: () => _go(context, '/member/home/qr'),
            ),
            _NavTile(
              icon: Icons.history,
              label: 'Mis accesos',
              onTap: () => _go(context, '/member/home/history'),
            ),
            const Spacer(),
            const Divider(height: 1),
            _NavTile(
              icon: Icons.logout,
              label: 'Cerrar sesión',
              onTap: () async {
                Scaffold.of(context).closeDrawer();
                await FirebaseAuth.instance.signOut();
                if (context.mounted) context.go('/login');
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  // Cierra solo el drawer (sin tocar la pila) y navega a la ruta anidada. Con
  // rutas hijas de /member/home, `go` arma la pila [Inicio, destino] desde la
  // URL, así "atrás" regresa a Inicio en vez de salir de la app.
  void _go(BuildContext context, String location) {
    Scaffold.of(context).closeDrawer();
    context.go(location);
  }
}

class _DrawerHeader extends StatelessWidget {
  const _DrawerHeader({required this.member});

  final Member? member;

  String get _initials {
    final name = member?.name ?? '';
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty);
    final letters = parts.take(2).map((p) => p[0].toUpperCase()).join();
    return letters.isEmpty ? '?' : letters;
  }

  @override
  Widget build(BuildContext context) {
    final photoUrl = member?.photoUrl;
    final hasPhoto = photoUrl != null && photoUrl.isNotEmpty;
    return InkWell(
      onTap: () {
        Scaffold.of(context).closeDrawer();
        context.go('/member/home/profile');
      },
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
        child: Row(
          children: [
            CircleAvatar(
              radius: 30,
              backgroundColor: OmniGymColors.primary.withValues(alpha: 0.2),
              backgroundImage: hasPhoto ? NetworkImage(photoUrl) : null,
              child: hasPhoto
                  ? null
                  : Text(
                      _initials,
                      style: const TextStyle(
                        color: OmniGymColors.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    member?.name ?? 'Socio',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: OmniGymColors.textPrimary,
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    member?.email ?? '',
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: OmniGymColors.textSecondary,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: OmniGymColors.textSecondary),
          ],
        ),
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: OmniGymColors.textSecondary),
      title: Text(
        label,
        style: const TextStyle(color: OmniGymColors.textPrimary),
      ),
      onTap: onTap,
    );
  }
}
