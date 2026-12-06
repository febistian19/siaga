import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/storage/prefs.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/date_helpers.dart';
import '../../shared/widgets/header_icon_button.dart';
import '../auth/auth_providers.dart';
import '../cuaca/cuaca_providers.dart';
import '../cuaca/models/weather.dart';
import '../cuaca/weather_icons.dart';
import '../gempa/gempa_providers.dart';
import '../gempa/models/earthquake.dart';
import '../gempa/widgets/magnitude_badge.dart';

const _lightBlue = Color(0xFFD3E4FF); // teks sekunder di kartu biru
const _deepBlue = Color(0xFF00315B); // ujung gradien kartu biru

void _soon(BuildContext context, String what) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(content: Text('$what dibuat di langkah berikutnya.')),
  );
}

class BerandaPage extends ConsumerWidget {
  const BerandaPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final user = ref.watch(authStateProvider).valueOrNull;
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;

    final fullName = user?.displayName?.trim() ?? '';
    final firstName = fullName.isEmpty ? 'Sobat' : fullName.split(' ').first;
    final greeting = greetingForHour(DateTime.now().hour);

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(weatherProvider);
          ref.invalidate(latestQuakeProvider);
          try {
            await Future.wait([
              ref.read(weatherProvider.future),
              ref.read(latestQuakeProvider.future),
            ]);
          } catch (_) {
            // Kartu menampilkan pesan gagal sendiri.
          }
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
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
                      Text('$greeting, $firstName',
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
                  onPressed: () => _soon(context, 'Notifikasi peringatan dini'),
                ),
              ],
            ),
            const SizedBox(height: 16),

            const _WeatherHeroCard(),
            const SizedBox(height: 16),

            const _LatestQuakeSection(),
            const SizedBox(height: 16),

            const _QuickMenu(),
            const SizedBox(height: 16),

            Center(
              child: Text('SUMBER: BMKG',
                  style: text.labelSmall?.copyWith(
                      color: s.onSurfaceVariant,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2)),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Cuaca

class _WeatherHeroCard extends ConsumerWidget {
  const _WeatherHeroCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(weatherProvider);
    return async.when(
      loading: () => const _CardPlaceholder(
        height: 210,
        child: CircularProgressIndicator(),
      ),
      error: (_, __) => _CardPlaceholder(
        height: 210,
        child: _RetryMessage(
          message: 'Gagal memuat cuaca.',
          onRetry: () => ref.invalidate(weatherProvider),
        ),
      ),
      data: (forecast) => _WeatherHeroContent(forecast: forecast),
    );
  }
}

class _WeatherHeroContent extends StatelessWidget {
  const _WeatherHeroContent({required this.forecast});
  final WeatherForecast forecast;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final cur = forecast.current(DateTime.now().toUtc());
    if (cur == null) return const SizedBox.shrink();
    final loc = forecast.location;

    Widget stat(IconData icon, String label, String value) => Row(
          children: [
            Icon(icon, size: 20, color: _lightBlue),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: text.labelSmall?.copyWith(
                        color: _lightBlue,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6)),
                Text(value,
                    style: text.labelLarge?.copyWith(
                        color: Colors.white, fontWeight: FontWeight.w600)),
              ],
            ),
          ],
        );

    return GestureDetector(
      onTap: () => context.go('/cuaca'),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.oceanBlue, _deepBlue],
          ),
          borderRadius: BorderRadius.circular(kRadiusCard),
          boxShadow: const [
            BoxShadow(
              color: Color(0x470B5FA5),
              blurRadius: 28,
              offset: Offset(0, 10),
              spreadRadius: -6,
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Icon(Symbols.location_on,
                              size: 14, color: _lightBlue),
                          const SizedBox(width: 6),
                          Text('LOKASI TERSIMPAN',
                              style: text.labelSmall?.copyWith(
                                  color: _lightBlue,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.6)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text('${loc.judul}, ${loc.kotaSingkat}',
                          style: text.titleMedium?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w600)),
                    ],
                  ),
                ),
                Text('Diperbarui ${forecast.diperbaruiJam} ${loc.zona}',
                    style: text.bodySmall?.copyWith(color: _lightBlue)),
              ],
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text('${cur.temp}°C',
                            style: text.headlineLarge?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.5)),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(cur.desc,
                              overflow: TextOverflow.ellipsis,
                              style: text.bodyMedium
                                  ?.copyWith(color: _lightBlue)),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    width: 56,
                    height: 56,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(kRadiusMd),
                    ),
                    child: Icon(
                      weatherIcon(cur.desc, night: cur.isNight),
                      size: 32,
                      color: weatherIconColor(cur.desc,
                          night: cur.isNight, other: _lightBlue),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.only(top: 12),
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(color: Colors.white.withValues(alpha: 0.15)),
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                      child: stat(Symbols.humidity_percentage, 'KELEMBAPAN',
                          '${cur.humidity}%')),
                  Expanded(
                      child: stat(Symbols.air, 'ANGIN',
                          '${cur.windSpeed.round()} km/j')),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------- Gempa

class _LatestQuakeSection extends ConsumerWidget {
  const _LatestQuakeSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final async = ref.watch(latestQuakeProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('GEMPA TERBARU',
                style: text.labelSmall?.copyWith(
                    color: s.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 1)),
            GestureDetector(
              onTap: () => context.go('/gempa'),
              child: Text('Lihat semua',
                  style: text.labelLarge?.copyWith(
                      color: s.primary, fontWeight: FontWeight.w600)),
            ),
          ],
        ),
        const SizedBox(height: 8),
        async.when(
          loading: () => const _CardPlaceholder(
            height: 170,
            child: CircularProgressIndicator(),
          ),
          error: (_, __) => _CardPlaceholder(
            height: 170,
            child: _RetryMessage(
              message: 'Gagal memuat data gempa.',
              onRetry: () => ref.invalidate(latestQuakeProvider),
            ),
          ),
          data: (quake) => _LatestQuakeCard(quake: quake),
        ),
      ],
    );
  }
}

/// Keterangan tsunami dari field "Potensi" BMKG. Null kalau BMKG tidak
/// menyebut tsunami (mis. "Gempa ini dirasakan untuk diteruskan...").
({String text, bool warn})? _tsunamiTag(String? potensi) {
  if (potensi == null) return null;
  final p = potensi.toLowerCase();
  if (p.contains('tidak berpotensi tsunami')) {
    return (text: 'Aman', warn: false);
  }
  if (p.contains('berpotensi tsunami')) {
    return (text: 'Berpotensi tsunami', warn: true);
  }
  return null;
}

class _LatestQuakeCard extends StatelessWidget {
  const _LatestQuakeCard({required this.quake});
  final Earthquake quake;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final style = magnitudeStyle(quake.magnitude, Theme.of(context).brightness);
    final tag = _tsunamiTag(quake.potensi);

    Widget info(IconData icon, String label, Widget value) => Row(
          children: [
            Icon(icon, size: 18, color: s.primary),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: text.labelSmall?.copyWith(
                        color: s.outline,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6)),
                value,
              ],
            ),
          ],
        );

    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(kRadiusCard),
        boxShadow: kCardShadow,
      ),
      child: Material(
        color: s.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(kRadiusCard),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => context.go('/gempa/detail', extra: quake),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    MagnitudeBadge(magnitude: quake.magnitude, size: 72),
                    const SizedBox(width: 16),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 10, vertical: 4),
                                decoration: BoxDecoration(
                                  color: style.container,
                                  borderRadius: BorderRadius.circular(9999),
                                ),
                                child: Text('Terasa ${style.label}',
                                    style: text.labelSmall?.copyWith(
                                        color: style.onContainer,
                                        fontWeight: FontWeight.w700)),
                              ),
                              Text(relativeTime(quake.time),
                                  style: text.bodySmall
                                      ?.copyWith(color: s.outline)),
                            ],
                          ),
                          const SizedBox(height: 6),
                          Text(quake.wilayah,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: text.titleMedium
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.only(top: 12),
                  decoration: BoxDecoration(
                    border: Border(
                      top: BorderSide(
                          color: s.outlineVariant.withValues(alpha: 0.4)),
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: info(
                          Symbols.schedule,
                          'WAKTU',
                          Text(quake.jam,
                              style: text.bodySmall?.copyWith(
                                  fontWeight: FontWeight.w500)),
                        ),
                      ),
                      Expanded(
                        child: info(
                          Symbols.vertical_align_bottom,
                          'KEDALAMAN',
                          Text.rich(
                            TextSpan(
                              style: text.bodySmall
                                  ?.copyWith(fontWeight: FontWeight.w500),
                              children: [
                                TextSpan(text: '${quake.depthKm} km'),
                                if (tag != null)
                                  TextSpan(
                                    text: ' • ${tag.text}',
                                    style: TextStyle(
                                      color: tag.warn ? s.error : s.tertiary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------- Layanan cepat

class _QuickMenu extends StatelessWidget {
  const _QuickMenu();

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    final items = <_MenuItem>[
      _MenuItem(Symbols.sensors, 'Gempa Terbaru', s.primary,
          s.surfaceContainerLow, () => context.go('/gempa')),
      _MenuItem(Symbols.crisis_alert, 'Gempa M5+', s.secondary,
          s.secondaryContainer.withValues(alpha: 0.6),
          () => context.go('/gempa?tab=1')),
      _MenuItem(Symbols.mobile_vibrate, 'Gempa Dirasakan', s.primary,
          s.surfaceContainerLow, () => context.go('/gempa?tab=2')),
      _MenuItem(Symbols.partly_cloudy_day, 'Prakiraan Cuaca', s.primary,
          s.surfaceContainerLow, () => context.go('/cuaca')),
      _MenuItem(Symbols.my_location, 'Lokasi Saya', s.primary,
          s.surfaceContainerLow, () => context.push('/lokasi')),
      _MenuItem(Symbols.shield, 'Tips Siaga', s.tertiary,
          s.tertiaryContainer.withValues(alpha: 0.6),
          () => _soon(context, 'Halaman Tips Siaga')),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('LAYANAN CEPAT',
            style: text.labelSmall?.copyWith(
                color: s.onSurfaceVariant,
                fontWeight: FontWeight.w700,
                letterSpacing: 1)),
        const SizedBox(height: 8),
        GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 8,
          crossAxisSpacing: 8,
          childAspectRatio: 0.88,
          children: [for (final item in items) _MenuTile(item: item)],
        ),
      ],
    );
  }
}

class _MenuItem {
  const _MenuItem(this.icon, this.label, this.iconColor, this.tileColor, this.onTap);
  final IconData icon;
  final String label;
  final Color iconColor;
  final Color tileColor;
  final VoidCallback onTap;
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({required this.item});
  final _MenuItem item;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(kRadiusCard),
        boxShadow: kCardShadow,
      ),
      child: Material(
        color: s.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(kRadiusCard),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: item.onTap,
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: item.tileColor,
                    borderRadius: BorderRadius.circular(kRadiusMd),
                  ),
                  child: Icon(item.icon, size: 22, color: item.iconColor),
                ),
                const SizedBox(height: 8),
                Text(item.label,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: text.bodySmall?.copyWith(fontWeight: FontWeight.w500)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------- Umum

class _CardPlaceholder extends StatelessWidget {
  const _CardPlaceholder({required this.height, required this.child});
  final double height;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      width: double.infinity,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(kRadiusCard),
        boxShadow: kCardShadow,
      ),
      child: child,
    );
  }
}

class _RetryMessage extends StatelessWidget {
  const _RetryMessage({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Symbols.wifi_off,
            size: 32, color: Theme.of(context).colorScheme.outline),
        const SizedBox(height: 8),
        Text(message),
        TextButton(onPressed: onRetry, child: const Text('Coba Lagi')),
      ],
    );
  }
}
