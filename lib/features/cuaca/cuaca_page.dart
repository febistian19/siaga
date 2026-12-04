import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/async_states.dart';
import '../../shared/widgets/page_header.dart';
import 'cuaca_providers.dart';
import 'models/weather.dart';
import 'weather_icons.dart';

class CuacaPage extends ConsumerWidget {
  const CuacaPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(weatherProvider);

    return SafeArea(
      child: Column(
        children: [
          const PageHeader(title: 'Cuaca'),
          Expanded(
            child: async.when(
              loading: () => const LoadingView(),
              error: (_, __) => ErrorView(
                message: 'Gagal memuat prakiraan cuaca. Periksa koneksi internetmu.',
                onRetry: () => ref.invalidate(weatherProvider),
              ),
              data: (forecast) => RefreshIndicator(
                onRefresh: () async {
                  ref.invalidate(weatherProvider);
                  await ref.read(weatherProvider.future);
                },
                child: _CuacaContent(forecast: forecast),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _CuacaContent extends StatelessWidget {
  const _CuacaContent({required this.forecast});
  final WeatherForecast forecast;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final nowUtc = DateTime.now().toUtc();
    final cur = forecast.current(nowUtc);
    if (cur == null) {
      return const Center(child: Text('Prakiraan cuaca belum tersedia.'));
    }
    final loc = forecast.location;
    final range = forecast.todayRange(nowUtc);
    final upcoming = forecast.upcoming(nowUtc);
    final days = forecast.days(nowUtc);

    Widget sectionLabel(String t) => Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 8),
          child: Text(t,
              style: text.labelSmall?.copyWith(
                  color: s.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1)),
        );

    BoxDecoration card() => BoxDecoration(
          color: s.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(kRadiusCard),
          boxShadow: kCardShadow,
        );

    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      children: [
        // Lokasi
        Row(
          children: [
            Icon(Icons.location_on_outlined, color: s.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(loc.judul,
                      style: text.titleMedium
                          ?.copyWith(fontWeight: FontWeight.w700)),
                  Text(loc.subjudul,
                      style: text.bodySmall
                          ?.copyWith(color: s.onSurfaceVariant)),
                ],
              ),
            ),
            TextButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                    content: Text('Pemilih lokasi dibuat di langkah berikutnya.')),
              ),
              child: const Text('Ganti Lokasi'),
            ),
          ],
        ),
        const SizedBox(height: 12),

        // Kartu utama
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [AppColors.oceanBlue, AppColors.oceanBlueLight],
            ),
            borderRadius: BorderRadius.circular(kRadiusCard),
            boxShadow: kCardShadow,
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('SAAT INI • ${cur.jam} ${loc.zona}',
                        style: text.labelSmall?.copyWith(
                            color: Colors.white70,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1)),
                    const SizedBox(height: 4),
                    Text('${cur.temp}°C',
                        style: text.displayMedium?.copyWith(
                            color: Colors.white,
                            fontWeight: FontWeight.w800,
                            height: 1.05)),
                    const SizedBox(height: 4),
                    Text(cur.desc,
                        style: text.titleMedium?.copyWith(
                            color: Colors.white, fontWeight: FontWeight.w600)),
                    if (range != null) ...[
                      const SizedBox(height: 4),
                      Text('Min ${range.min}° / Maks ${range.max}°',
                          style:
                              text.bodySmall?.copyWith(color: Colors.white70)),
                    ],
                  ],
                ),
              ),
              Icon(weatherIcon(cur.desc, night: cur.isNight),
                  size: 72, color: Colors.white),
            ],
          ),
        ),

        // Per 3 jam
        if (upcoming.isNotEmpty) ...[
          sectionLabel('PRAKIRAAN PER 3 JAM'),
          SizedBox(
            height: 112,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: upcoming.length,
              separatorBuilder: (_, __) => const SizedBox(width: 10),
              itemBuilder: (context, i) {
                final p = upcoming[i];
                return Container(
                  width: 72,
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  decoration: card(),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(p.jam,
                          style: text.labelMedium
                              ?.copyWith(color: s.onSurfaceVariant)),
                      Icon(weatherIcon(p.desc, night: p.isNight),
                          color: s.primary),
                      Text('${p.temp}°',
                          style: text.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                );
              },
            ),
          ),
        ],

        // 3 hari
        sectionLabel('PRAKIRAAN 3 HARI'),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          decoration: card(),
          child: Column(
            children: [
              for (var i = 0; i < days.length; i++) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 12),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 88,
                        child: Text(days[i].label,
                            style: text.bodyMedium
                                ?.copyWith(fontWeight: FontWeight.w700)),
                      ),
                      Icon(weatherIcon(days[i].desc), color: s.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(days[i].desc,
                            style: text.bodyMedium
                                ?.copyWith(color: s.onSurfaceVariant)),
                      ),
                      Text('${days[i].minTemp}° / ${days[i].maxTemp}°',
                          style: text.bodyMedium
                              ?.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
                if (i != days.length - 1)
                  Divider(height: 1, color: s.outlineVariant),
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
                  icon: Icons.water_drop_outlined,
                  label: 'KELEMBAPAN',
                  value: '${cur.humidity}%'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _DetailTile(
                  icon: Icons.air,
                  label: 'ANGIN',
                  value: '${cur.windSpeed.round()} km/j'
                      '${cur.windFrom.isEmpty ? '' : ' • ${cur.windFrom}'}'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: _DetailTile(
                  icon: Icons.cloud_outlined,
                  label: 'TUTUPAN AWAN',
                  value: '${cur.cloud}%'),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: _DetailTile(
                  icon: Icons.visibility_outlined,
                  label: 'JARAK PANDANG',
                  value: cur.visibilityLabel ?? '—'),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Center(
          child: Text('SUMBER: BMKG',
              style: text.labelSmall?.copyWith(
                  color: s.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2)),
        ),
      ],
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
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: s.primary),
          const SizedBox(height: 10),
          Text(label,
              style: text.labelSmall?.copyWith(
                  color: s.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1)),
          const SizedBox(height: 2),
          Text(value,
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
