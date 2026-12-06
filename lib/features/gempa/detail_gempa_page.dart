import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:flutter/services.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import 'models/earthquake.dart';

class DetailGempaPage extends StatelessWidget {
  const DetailGempaPage({super.key, required this.quake});
  final Earthquake quake;

  Future<void> _copySummary(BuildContext context) async {
    final summary = StringBuffer()
      ..writeln('Gempa M ${quake.magnitudeText} • ${quake.waktuLengkap}')
      ..writeln(quake.wilayah)
      ..writeln('Kedalaman ${quake.depthKm} km • ${quake.koordinat}');
    if (quake.potensi != null) summary.writeln(quake.potensi);
    summary.write('Sumber: BMKG');

    await Clipboard.setData(ClipboardData(text: summary.toString()));
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ringkasan gempa disalin.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final style = magnitudeStyle(quake.magnitude, Theme.of(context).brightness);

    Widget label(String t) => Text(t,
        style: text.labelSmall?.copyWith(
            color: s.onSurfaceVariant,
            fontWeight: FontWeight.w700,
            letterSpacing: 1));

    BoxDecoration card() => BoxDecoration(
          color: s.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(kRadiusCard),
          boxShadow: kCardShadow,
        );

    final rows = <(String, String)>[
      ('Waktu', quake.waktuLengkap),
      ('Koordinat', quake.koordinat),
      ('Kedalaman', '${quake.depthKm} km'),
      ('Wilayah', quake.wilayah),
      if (quake.potensi != null) ('Potensi', quake.potensi!),
      if (quake.dirasakan != null) ('Dirasakan', quake.dirasakan!),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('Detail Gempa')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          label('PETA GUNCANGAN'),
          const SizedBox(height: 8),
          Container(
            height: 300,
            clipBehavior: Clip.antiAlias,
            decoration: card(),
            child: InteractiveViewer(
              maxScale: 4,
              child: Image.network(
                quake.shakemapUrl,
                fit: BoxFit.contain,
                loadingBuilder: (context, child, progress) => progress == null
                    ? child
                    : const Center(child: CircularProgressIndicator()),
                errorBuilder: (context, error, stack) => Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Symbols.map, size: 40, color: s.outline),
                        const SizedBox(height: 8),
                        Text('Peta guncangan belum tersedia untuk gempa ini.',
                            textAlign: TextAlign.center,
                            style: text.bodySmall
                                ?.copyWith(color: s.onSurfaceVariant)),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: card(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                label('MAGNITUDO'),
                const SizedBox(height: 4),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(quake.magnitudeText,
                        style: text.displayLarge?.copyWith(
                            fontWeight: FontWeight.w800,
                            fontSize: 56,
                            height: 1.05,
                            color: s.onSurface,
                            fontFeatures: const [FontFeature.tabularFigures()])),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: style.container,
                        borderRadius: BorderRadius.circular(9999),
                      ),
                      child: Text('Terasa ${style.label}',
                          style: text.labelMedium?.copyWith(
                              color: style.onContainer,
                              fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(quake.wilayah,
                    style: text.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            decoration: card(),
            child: Column(
              children: [
                for (var i = 0; i < rows.length; i++) ...[
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SizedBox(
                          width: 96,
                          child: Text(rows[i].$1,
                              style: text.bodyMedium
                                  ?.copyWith(color: s.onSurfaceVariant)),
                        ),
                        Expanded(
                          child: Text(rows[i].$2,
                              style: text.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w600)),
                        ),
                      ],
                    ),
                  ),
                  if (i != rows.length - 1)
                    Divider(height: 1, color: s.outlineVariant),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: () => _copySummary(context),
            icon: const Icon(Symbols.content_copy),
            label: const Text('Salin Ringkasan'),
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
    );
  }
}
