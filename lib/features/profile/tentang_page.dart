import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';

class TentangPage extends StatelessWidget {
  const TentangPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    Widget section(String title, List<Widget> children) => Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: s.surfaceContainerLowest,
            borderRadius: BorderRadius.circular(kRadiusCard),
            boxShadow: kCardShadow,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title.toUpperCase(),
                  style: text.labelSmall?.copyWith(
                      color: s.outline,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1)),
              const SizedBox(height: 8),
              ...children,
            ],
          ),
        );

    Widget body(String t) => Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(t,
              style: text.bodyMedium?.copyWith(color: s.onSurfaceVariant)),
        );

    return Scaffold(
      appBar: AppBar(title: const Text('Tentang Siaga')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          Center(
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: const BoxDecoration(
                    color: AppColors.oceanBlue,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Symbols.monitor_heart,
                      size: 44, color: Colors.white),
                ),
                const SizedBox(height: 12),
                Text('Siaga',
                    style: text.headlineMedium
                        ?.copyWith(fontWeight: FontWeight.w800)),
                Text('Versi 1.0.0',
                    style: text.bodySmall?.copyWith(color: s.onSurfaceVariant)),
                const SizedBox(height: 8),
                Text('Informasi gempa dan cuaca, selalu siap',
                    textAlign: TextAlign.center,
                    style: text.bodyMedium?.copyWith(color: s.onSurfaceVariant)),
              ],
            ),
          ),
          const SizedBox(height: 24),
          section('Tentang aplikasi', [
            body('Siaga menampilkan gempa bumi terbaru, gempa M 5.0+, dan gempa '
                'yang dirasakan, serta prakiraan cuaca sampai tingkat '
                'kelurahan untuk lokasi yang kamu simpan.'),
          ]),
          section('Sumber data', [
            Text('BMKG',
                style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            body('Data gempa bumi dan prakiraan cuaca berasal dari Data Terbuka '
                'Badan Meteorologi, Klimatologi, dan Geofisika (data.bmkg.go.id). '
                'Sumber: BMKG.'),
            const SizedBox(height: 4),
            Text('Daftar wilayah',
                style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            body('Kode dan nama wilayah dari proyek cahyadsn/wilayah (lisensi MIT), '
                'berdasarkan Kepmendagri No 300.2.2-2138 Tahun 2025.'),
            const SizedBox(height: 4),
            Text('Peta dasar',
                style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            body('Peta lokasi gempa memakai ubin peta © OpenStreetMap '
                'contributors (openstreetmap.org/copyright).'),
          ]),
          section('Penting', [
            body('Siaga adalah proyek pembelajaran dan bukan aplikasi resmi BMKG. '
                'Untuk informasi resmi dan peringatan dini, rujuk BMKG '
                '(bmkg.go.id).'),
            body('Notifikasi gempa dikirim lewat pengecekan berkala di perangkat '
                '(sekitar tiap 15 menit), bukan push real-time, dan dapat '
                'tertunda saat HP dalam mode hemat baterai.'),
          ]),
          section('Dibuat dengan', [
            body('Flutter, Firebase (Authentication dan Cloud Firestore), '
                'dan Riverpod.'),
          ]),
        ],
      ),
    );
  }
}
