import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import 'models/earthquake.dart';
import 'widgets/epicenter_map.dart';

class DetailGempaPage extends StatelessWidget {
  const DetailGempaPage({super.key, required this.quake});
  final Earthquake quake;

  String get _summary {
    final b = StringBuffer()
      ..writeln('Gempa M ${quake.magnitudeText} • ${quake.waktuLengkap}')
      ..writeln(quake.wilayah)
      ..writeln('Kedalaman ${quake.depthKm} km • ${quake.koordinat}');
    if (quake.potensi != null) b.writeln(quake.potensi);
    b.write('Sumber: BMKG');
    return b.toString();
  }

  /// Membuka menu bagikan Android. Jika gagal, ringkasan disalin.
  Future<void> _share(BuildContext context) async {
    try {
      await SharePlus.instance.share(
        ShareParams(text: _summary, subject: 'Gempa M ${quake.magnitudeText}'),
      );
    } catch (_) {
      await Clipboard.setData(ClipboardData(text: _summary));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text(
                  'Tidak bisa membuka menu bagikan. Ringkasan gempa disalin.')),
        );
      }
    }
  }

  Color _potensiColor(String potensi, ColorScheme s) {
    final p = potensi.toLowerCase();
    if (p.contains('tidak berpotensi tsunami')) return s.tertiary;
    if (p.contains('berpotensi tsunami')) return s.error;
    return s.onSurface;
  }

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final style = magnitudeStyle(quake.magnitude, Theme.of(context).brightness);
    final topInset = MediaQuery.paddingOf(context).top;
    final heroHeight = 208.0 + topInset;

    BoxDecoration card() => BoxDecoration(
          color: s.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(kRadiusCard),
          boxShadow: kCardShadow,
        );

    Widget label(String t) => Text(t,
        style: text.labelSmall?.copyWith(
            fontSize: 11,
            color: s.outline,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.6));

    Widget overlayPill(String t, {bool strong = false}) => Container(
          padding: EdgeInsets.symmetric(horizontal: strong ? 12 : 8, vertical: 4),
          decoration: BoxDecoration(
            color: s.surfaceContainerLowest.withValues(alpha: strong ? 0.95 : 0.8),
            borderRadius: BorderRadius.circular(9999),
          ),
          child: Text(t,
              style: text.labelSmall?.copyWith(
                  fontSize: strong ? 11 : 9,
                  color: strong ? s.onSurface : s.onSurfaceVariant,
                  fontWeight: strong ? FontWeight.w700 : FontWeight.w500,
                  letterSpacing: strong ? 0.6 : 0)),
        );

    final rows = <(String, Widget)>[
      (
        'Waktu',
        Text(quake.waktuLengkap,
            textAlign: TextAlign.right,
            style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
      ),
      (
        'Koordinat',
        Text(quake.koordinat,
            textAlign: TextAlign.right,
            style: GoogleFonts.jetBrainsMono(
                fontSize: 12, fontWeight: FontWeight.w500, color: s.onSurface)),
      ),
      (
        'Kedalaman',
        Text('${quake.depthKm} km',
            textAlign: TextAlign.right,
            style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
      ),
      (
        'Wilayah',
        Text(quake.wilayah,
            textAlign: TextAlign.right,
            style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
      ),
      if (quake.potensi != null)
        (
          'Potensi',
          Text(quake.potensi!,
              textAlign: TextAlign.right,
              style: text.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: _potensiColor(quake.potensi!, s))),
        ),
      if (quake.dirasakan != null)
        (
          'Dirasakan',
          Text(quake.dirasakan!,
              textAlign: TextAlign.right,
              style: text.bodyMedium?.copyWith(fontWeight: FontWeight.w500)),
        ),
    ];

    return Scaffold(
      body: Stack(
        children: [
          // Peta lokasi pusat gempa (lebar penuh, tetap di belakang)
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: heroHeight,
            child: EpicenterMap(
              lat: quake.lat,
              lon: quake.lon,
              accent: style.background,
            ),
          ),

          // Isi halaman, bergulir di atas peta dengan tumpang tindih 24 px
          Positioned.fill(
            child: ListView(
              padding: EdgeInsets.fromLTRB(16, heroHeight - 24, 16, 24),
              children: [
                // Kartu magnitudo
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: card(),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 16, vertical: 8),
                        decoration: BoxDecoration(
                          color: style.background,
                          borderRadius: BorderRadius.circular(kRadiusMd),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text('MAGNITUDO',
                                style: text.labelSmall?.copyWith(
                                    fontSize: 10,
                                    color:
                                        style.foreground.withValues(alpha: 0.85),
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: 0.6)),
                            Text(quake.magnitudeText,
                                style: text.headlineLarge?.copyWith(
                                    fontSize: 32,
                                    height: 1.1,
                                    color: style.foreground,
                                    fontWeight: FontWeight.w800,
                                    fontFeatures: const [
                                      FontFeature.tabularFigures()
                                    ])),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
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
                                      fontSize: 11,
                                      color: style.onContainer,
                                      fontWeight: FontWeight.w700)),
                            ),
                            const SizedBox(height: 6),
                            Text(quake.wilayah,
                                style: text.titleMedium?.copyWith(
                                    fontSize: 16, fontWeight: FontWeight.w700)),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Parameter gempa
                Container(
                  padding: const EdgeInsets.all(20),
                  decoration: card(),
                  child: Column(
                    children: [
                      for (var i = 0; i < rows.length; i++)
                        Padding(
                          padding: EdgeInsets.only(
                              bottom: i == rows.length - 1 ? 0 : 12),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 92,
                                child: Padding(
                                  padding: const EdgeInsets.only(top: 2),
                                  child: label(rows[i].$1.toUpperCase()),
                                ),
                              ),
                              Expanded(child: rows[i].$2),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                // Peta guncangan resmi BMKG (ShakeMap)
                Container(
                  decoration: card(),
                  clipBehavior: Clip.antiAlias,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
                        child: label('PETA GUNCANGAN RESMI BMKG'),
                      ),
                      SizedBox(
                        height: 320,
                        child: InteractiveViewer(
                          maxScale: 4,
                          child: Image.network(
                            quake.shakemapUrl,
                            fit: BoxFit.contain,
                            loadingBuilder: (context, child, progress) =>
                                progress == null
                                    ? child
                                    : const Center(
                                        child: CircularProgressIndicator()),
                            errorBuilder: (context, error, stack) => Center(
                              child: Padding(
                                padding: const EdgeInsets.all(24),
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Symbols.map,
                                        size: 40, color: s.outline),
                                    const SizedBox(height: 8),
                                    Text(
                                        'Peta guncangan resmi belum tersedia untuk gempa ini.',
                                        textAlign: TextAlign.center,
                                        style: text.bodySmall?.copyWith(
                                            color: s.onSurfaceVariant)),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
                        child: Text('Cubit untuk memperbesar',
                            style: text.bodySmall
                                ?.copyWith(color: s.onSurfaceVariant)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                ElevatedButton.icon(
                  onPressed: () => _share(context),
                  icon: const Icon(Symbols.share),
                  label: const Text('Bagikan'),
                ),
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

          // Tombol kembali dan label di atas peta
          Positioned(
            top: topInset + 16,
            left: 16,
            child: Material(
              color: s.surfaceContainerLowest,
              shape: const CircleBorder(),
              elevation: 2,
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: () =>
                    context.canPop() ? context.pop() : context.go('/gempa'),
                child: const SizedBox(
                  width: 40,
                  height: 40,
                  child: Icon(Symbols.arrow_back, size: 20),
                ),
              ),
            ),
          ),
          Positioned(
            top: topInset + 16,
            right: 16,
            child: overlayPill('PUSAT GEMPA', strong: true),
          ),
          Positioned(
            top: topInset + 16 + 28,
            right: 16,
            child: overlayPill('© OpenStreetMap contributors'),
          ),
        ],
      ),
    );
  }
}
