import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/prefs.dart';
import '../../core/theme/app_theme.dart';
import '../auth/auth_providers.dart';

/// Versi sementara: cukup untuk menguji login, mode gelap, dan keluar.
/// Tampilan lengkap sesuai desain dibuat di langkah Profil.
class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  Future<void> _confirmLogout(BuildContext context, WidgetRef ref) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Keluar dari akun?'),
        content: const Text('Kamu bisa masuk kembali kapan saja.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Keluar')),
        ],
      ),
    );
    if (ok == true) await ref.read(authRepositoryProvider).signOut();
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final user = ref.watch(authStateProvider).valueOrNull;
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final name = (user?.displayName?.trim().isNotEmpty ?? false)
        ? user!.displayName!
        : 'Pengguna Siaga';

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Text('Profil',
              style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: s.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(kRadiusCard),
              boxShadow: kCardShadow,
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: s.primaryContainer,
                  backgroundImage: user?.photoURL != null
                      ? NetworkImage(user!.photoURL!)
                      : null,
                  child: user?.photoURL == null
                      ? Text(name[0].toUpperCase(),
                          style: text.titleLarge
                              ?.copyWith(color: s.onPrimaryContainer))
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          style: text.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      Text(user?.email ?? '',
                          style: text.bodyMedium
                              ?.copyWith(color: s.onSurfaceVariant)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: s.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(kRadiusCard),
              boxShadow: kCardShadow,
            ),
            child: SwitchListTile(
              secondary: const Icon(Icons.dark_mode_outlined),
              title: const Text('Mode Gelap'),
              value: isDark,
              onChanged: (v) =>
                  ref.read(themeModeProvider.notifier).setDark(v),
            ),
          ),
          const SizedBox(height: 24),
          OutlinedButton.icon(
            onPressed: () => _confirmLogout(context, ref),
            icon: Icon(Icons.logout, color: s.error),
            label: Text('Keluar', style: TextStyle(color: s.error)),
          ),
        ],
      ),
    );
  }
}
