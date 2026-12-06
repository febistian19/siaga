import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../core/storage/prefs.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/async_states.dart';
import '../../shared/widgets/header_icon_button.dart';
import 'cuaca_providers.dart';
import 'models/weather.dart';
import 'weather_icons.dart';

// Warna kartu biru dari design system.
const _lightBlue = Color(0xFFD3E4FF);
const _deepBlue = Color(0xFF00315B);

class CuacaPage extends ConsumerWidget {
  const CuacaPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(weatherProvider);

    return SafeArea(
      child: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(weatherProvider);
          try {
            await ref.read(weatherProvider.future);
          } catch (_) {
            // Pesan gagal ditampilkan di layar.
          }
        },
        child: ListView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 24),
          children: [
            _Header(location: async.valueOrNull?.location),
            const SizedBox(height: 16),
            ...async.when(
              loading: () => const [
                SizedBox(height: 320, child: LoadingView()),
              ],
              error: (_, __) => [
                SizedBox(
                  height: 320,
                  child: ErrorView(
                    message:
                        'Gagal memuat prakiraan cuaca. Periksa koneksi internetmu.',
                    onRetry: () => ref.invalidate(weatherProvider),
                  ),
                ),
              ],
              data: (forecast) => _content(context, forecast),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, WeatherForecast forecast) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final nowUtc = DateTime.now().toUtc();
    final cur = forecast.current(nowUtc);
    if (cur == null) {
      return const [Center(child: Text('Prakiraan cuaca belum tersedia.'))];
    }
    final loc = forecast.location;
    final range = forecast.todayRange(nowUtc);
    final upcoming = forecast.upcoming(nowUtc);
    final days = forecast.days(nowUtc);

    Widget sectionLabel(String t) => Padding(
          padding: const EdgeInsets.only(top: 24, bottom: 8),
          child: Text(t,
              style: text.labelSmall?.copyWith(
                  fontSize: 11,
                  color: s.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1)),
        );

    return [
      // Kartu utama
      Container(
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
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('SAAT INI • ${cur.jam} ${loc.zona}',
                      style: text.labelSmall?.copyWith(
                          fontSize: 11,
                          color: _lightBlue,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 0.6)),
                  const SizedBox(height: 4),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text('${cur.temp}°C',
                          style: text.headlineLarge?.copyWith(
                              fontSize: 32,
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.5)),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(cur.desc,
                            overflow: TextOverflow.ellipsis,
                            style: text.titleMedium?.copyWith(
                                fontSize: 16,
                                color: _lightBlue,
                                fontWeight: FontWeight.w600)),
                      ),
                    ],
                  ),
                  if (range != null) ...[
                    const SizedBox(height: 4),
                    Text('Min ${range.min}° / Maks ${range.max}°',
                        style: text.bodySmall?.copyWith(
                            fontSize: 12,
                            color: _lightBlue,
                            fontWeight: FontWeight.w500)),
                  ],
                ],
              ),
            ),
            const SizedBox(width: 12),
            Container(
              width: 64,
              height: 64,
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

      // Per 3 jam
      if (upcoming.isNotEmpty) ...[
        sectionLabel('PRAKIRAAN PER 3 JAM'),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            children: [
              for (var i = 0; i < upcoming.length; i++) ...[
                _HourChip(point: upcoming[i], highlighted: i == 0),
                if (i != upcoming.length - 1) const SizedBox(width: 8),
              ],
            ],
          ),
        ),
      ],

      // 3 hari
      sectionLabel('PRAKIRAAN 3 HARI'),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: s.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(kRadiusCard),
          boxShadow: kCardShadow,
        ),
        child: Column(
          children: [
            for (var i = 0; i < days.length; i++) ...[
              _DayRow(day: days[i]),
              if (i != days.length - 1)
                Divider(
                  height: 1,
                  color: s.outlineVariant.withValues(alpha: 0.4),
                ),
            ],
          ],
        ),
      ),

      // Detail
      sectionLabel('DETAIL CUACA'),
      Row(
        children: [
          Expanded(
            child: _DetailTile(
              icon: Symbols.humidity_percentage,
              label: 'KELEMBAPAN',
              value: '${cur.humidity}%',
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _DetailTile(
              icon: Symbols.air,
              label: 'ANGIN',
              value: '${cur.windSpeed.round()} km/j',
            ),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Row(
        children: [
          Expanded(
            child: _DetailTile(
              icon: Symbols.cloud,
              label: 'TUTUPAN AWAN',
              value: '${cur.cloud}%',
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            child: _DetailTile(
              icon: Symbols.visibility,
              label: 'JARAK PANDANG',
              value: cur.visibilityLabel ?? '—',
            ),
          ),
        ],
      ),
      const SizedBox(height: 24),
      Center(
        child: Text('SUMBER: BMKG',
            style: text.labelSmall?.copyWith(
                color: s.onSurfaceVariant,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2)),
      ),
    ];
  }
}

class _Header extends ConsumerWidget {
  const _Header({required this.location});
  final WeatherLocation? location;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    final loc = location;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('SIAGA • BMKG',
                  style: text.labelSmall?.copyWith(
                      fontSize: 11,
                      color: s.primary,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2)),
              const SizedBox(height: 4),
              Text('Cuaca',
                  style: text.headlineMedium?.copyWith(
                      fontSize: 24, fontWeight: FontWeight.w800)),
              const SizedBox(height: 4),
              Text(
                loc == null ? 'Memuat lokasi…' : '${loc.judul}, ${loc.subjudul}',
                style: text.bodySmall
                    ?.copyWith(fontSize: 12, color: s.onSurfaceVariant),
              ),
            ],
          ),
        ),
        const SizedBox(width: 12),
        Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                HeaderIconButton(
                  icon: isDark ? Symbols.light_mode : Symbols.dark_mode,
                  tooltip: isDark ? 'Mode terang' : 'Mode gelap',
                  onPressed: () =>
                      ref.read(themeModeProvider.notifier).setDark(!isDark),
                ),
                const SizedBox(width: 8),
                HeaderIconButton(
                  icon: Symbols.notifications,
                  tooltip: 'Notifikasi peringatan dini',
                  showDot: true,
                  onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text(
                            'Notifikasi peringatan dini belum tersedia di versi ini.')),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Material(
              color: s.primaryContainer.withValues(alpha: 0.6),
              borderRadius: BorderRadius.circular(9999),
              child: InkWell(
                borderRadius: BorderRadius.circular(9999),
                onTap: () => context.push('/lokasi'),
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Symbols.location_on,
                          size: 14, color: s.onPrimaryContainer),
                      const SizedBox(width: 4),
                      Text('Ganti Lokasi',
                          style: text.labelSmall?.copyWith(
                              fontSize: 11,
                              color: s.onPrimaryContainer,
                              fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Chip prakiraan per 3 jam. Chip pertama (interval berikutnya) disorot biru.
class _HourChip extends StatelessWidget {
  const _HourChip({required this.point, required this.highlighted});
  final WeatherPoint point;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final fg = highlighted ? s.onPrimary : s.onSurface;
    final iconColor = weatherIconColor(
      point.desc,
      night: point.isNight,
      other: highlighted
          ? _lightBlue
          : (point.isNight ? s.onSurfaceVariant : s.primary),
    );

    return Container(
      constraints: const BoxConstraints(minWidth: 76),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: highlighted ? s.primary : s.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(kRadiusCard),
        boxShadow: kCardShadow,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(point.jam,
              style: text.bodySmall?.copyWith(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: highlighted
                      ? s.onPrimary.withValues(alpha: 0.85)
                      : s.outline,
                  fontFeatures: const [FontFeature.tabularFigures()])),
          const SizedBox(height: 6),
          Icon(weatherIcon(point.desc, night: point.isNight),
              size: 20, color: iconColor),
          const SizedBox(height: 6),
          Text('${point.temp}°',
              style: text.labelLarge?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: fg,
                  fontFeatures: const [FontFeature.tabularFigures()])),
        ],
      ),
    );
  }
}

class _DayRow extends StatelessWidget {
  const _DayRow({required this.day});
  final DaySummary day;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final rainy = day.desc.toLowerCase().contains('hujan');
    final color = weatherIconColor(day.desc,
        night: false, other: rainy ? s.primary : s.onSurfaceVariant);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          SizedBox(
            width: 96,
            child: Text(day.label,
                style: text.labelLarge
                    ?.copyWith(fontSize: 14, fontWeight: FontWeight.w600)),
          ),
          Expanded(
            child: Row(
              children: [
                Icon(weatherIcon(day.desc), size: 16, color: color),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(day.desc,
                      overflow: TextOverflow.ellipsis,
                      style: text.bodySmall?.copyWith(
                          fontSize: 12, color: s.onSurfaceVariant)),
                ),
              ],
            ),
          ),
          Text('${day.minTemp}° / ${day.maxTemp}°',
              style: text.labelLarge?.copyWith(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  fontFeatures: const [FontFeature.tabularFigures()])),
        ],
      ),
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile(
      {required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: s.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(kRadiusCard),
        boxShadow: kCardShadow,
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: s.surfaceContainerLow,
              borderRadius: BorderRadius.circular(kRadiusMd),
            ),
            child: Icon(icon, size: 20, color: s.primary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.labelSmall?.copyWith(
                        fontSize: 10,
                        color: s.outline,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.6)),
                const SizedBox(height: 2),
                Text(value,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: text.titleMedium?.copyWith(
                        fontSize: 16, fontWeight: FontWeight.w700)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
