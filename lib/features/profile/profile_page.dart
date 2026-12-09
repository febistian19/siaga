import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/storage/prefs.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/header_icon_button.dart';
import '../auth/auth_providers.dart';
import '../lokasi/lokasi_providers.dart';
import '../notifikasi/notifikasi_controller.dart';
import '../notifikasi/notifikasi_settings_card.dart';

class ProfilePage extends ConsumerWidget {
  const ProfilePage({super.key});

  /// "Febi Pratama" -> "FP", "Febi" -> "F"
  static String _initials(String name) {
    final parts =
        name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    final first = parts.first[0];
    final second = parts.length > 1 ? parts[1][0] : '';
    return (first + second).toUpperCase();
  }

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

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final user = ref.watch(authStateProvider).valueOrNull;
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final notif = ref.watch(notifikasiProvider);
    final savedCount =
        ref.watch(savedLocationsProvider).valueOrNull?.length ?? 0;

    final rawName = user?.displayName?.trim() ?? '';
    final name = rawName.isEmpty ? 'Pengguna Siaga' : rawName;
    final photo = user?.photoURL;

    BoxDecoration card({Color? color}) => BoxDecoration(
          color: color ?? s.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(kRadiusCard),
          boxShadow: kCardShadow,
        );

    Widget sectionLabel(String t) => Padding(
          padding: const EdgeInsets.only(top: 8),
          child: Text(t,
              style: text.labelSmall?.copyWith(
                  color: s.outline,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1)),
        );

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
        children: [
          // Header
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('SIAGA • BMKG',
                        style: text.labelSmall?.copyWith(
                            color: s.primary,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.2)),
                    const SizedBox(height: 4),
                    Text('Profil',
                        style: text.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.w800)),
                  ],
                ),
              ),
              HeaderIconButton(
                icon: isDark
                    ? Symbols.light_mode
                    : Symbols.dark_mode,
                tooltip: isDark ? 'Mode terang' : 'Mode gelap',
                onPressed: () =>
                    ref.read(themeModeProvider.notifier).setDark(!isDark),
              ),
              const SizedBox(width: 8),
              HeaderIconButton(
                icon: Symbols.notifications,
                tooltip: 'Notifikasi peringatan dini',
                showDot: true,
                onPressed: () => _toast(
                    context, 'Atur notifikasi gempa di bagian Pengaturan di bawah.'),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Identitas
          Container(
            padding: const EdgeInsets.all(20),
            decoration: card(),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 28,
                  backgroundColor: s.primaryContainer,
                  backgroundImage: photo != null ? NetworkImage(photo) : null,
                  child: photo == null
                      ? Text(_initials(name),
                          style: text.titleLarge?.copyWith(
                              color: s.onPrimaryContainer,
                              fontWeight: FontWeight.w800))
                      : null,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleLarge
                              ?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 2),
                      Text(user?.email ?? '',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: text.bodyMedium
                              ?.copyWith(color: s.onSurfaceVariant)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),

          // Lokasi tersimpan
          Container(
            decoration: card(),
            child: Material(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(kRadiusCard),
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: () => context.push('/lokasi'),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: s.primaryContainer.withValues(alpha: 0.7),
                          borderRadius: BorderRadius.circular(kRadiusMd),
                        ),
                        child: Icon(Symbols.bookmark, color: s.primary),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('LOKASI TERSIMPAN',
                                style: text.labelSmall?.copyWith(
                                    color: s.outline,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.6)),
                            Text(
                              savedCount == 0
                                  ? 'Belum ada lokasi'
                                  : '$savedCount Lokasi Favorit',
                              style: text.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w800),
                            ),
                          ],
                        ),
                      ),
                      Icon(Symbols.chevron_right, color: s.outline),
                    ],
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),

          // Pengaturan
          sectionLabel('PENGATURAN'),
          const SizedBox(height: 8),
          Container(
            decoration: card(),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(
              children: [
                _SettingRow(
                  icon: Symbols.dark_mode,
                  title: 'Mode Gelap',
                  trailing: Switch(
                    value: isDark,
                    onChanged: (v) =>
                        ref.read(themeModeProvider.notifier).setDark(v),
                  ),
                ),
                _SettingRow(
                  icon: Symbols.notifications_active,
                  title: 'Notifikasi Gempa',
                  subtitle: notif.enabled
                      ? 'Aktif • cek tiap ±15 menit'
                      : 'Nonaktif',
                  trailing: Switch(
                    value: notif.enabled,
                    onChanged: notif.busy
                        ? null
                        : (v) async {
                            final error = await ref
                                .read(notifikasiProvider.notifier)
                                .setEnabled(v);
                            if (error != null && context.mounted) {
                              _toast(context, error);
                            }
                          },
                  ),
                ),
                _SettingRow(
                  icon: Symbols.info,
                  title: 'Tentang Siaga',
                  trailing: Icon(Symbols.chevron_right, color: s.outline),
                  onTap: () => context.push('/tentang'),
                ),
              ],
            ),
          ),
          if (notif.enabled) ...[
            const SizedBox(height: 12),
            const NotifikasiSettingsCard(),
          ],
          const SizedBox(height: 12),

          // Sumber data
          Container(
            padding: const EdgeInsets.all(16),
            decoration: card(color: s.surfaceContainerLow),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: s.primaryContainer,
                    borderRadius: BorderRadius.circular(kRadiusMd),
                  ),
                  child: Icon(Symbols.verified_user,
                      color: s.onPrimaryContainer),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Sumber Data',
                          style: text.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 2),
                      Text(
                        'Badan Meteorologi, Klimatologi, dan Geofisika Republik Indonesia.',
                        style: text.bodySmall
                            ?.copyWith(color: s.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Keluar
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: s.errorContainer,
              foregroundColor: s.onErrorContainer,
            ),
            onPressed: () => _confirmLogout(context, ref),
            icon: const Icon(Symbols.logout),
            label: const Text('Keluar'),
          ),
        ],
      ),
    );
  }
}

class _SettingRow extends StatelessWidget {
  const _SettingRow({
    required this.icon,
    required this.title,
    required this.trailing,
    this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(kRadius),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 8),
        child: Row(
          children: [
            Icon(icon, color: s.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title,
                      style: text.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w600)),
                  if (subtitle != null)
                    Text(subtitle!,
                        style: text.bodySmall
                            ?.copyWith(color: s.onSurfaceVariant)),
                ],
              ),
            ),
            trailing,
          ],
        ),
      ),
    );
  }
}
