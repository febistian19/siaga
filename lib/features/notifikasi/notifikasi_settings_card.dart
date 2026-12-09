import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_theme.dart';
import 'notif_prefs.dart';
import 'notifikasi_controller.dart';

/// Pengaturan lanjutan yang tampil saat Notifikasi Gempa menyala.
class NotifikasiSettingsCard extends ConsumerWidget {
  const NotifikasiSettingsCard({super.key});

  void _toast(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final notif = ref.watch(notifikasiProvider);
    final controller = ref.read(notifikasiProvider.notifier);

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
          Text('BATAS MAGNITUDO',
              style: text.labelSmall?.copyWith(
                  color: s.outline,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            children: [
              for (final m in NotifPrefs.magnitudeOptions)
                ChoiceChip(
                  label: Text('M ${m.toStringAsFixed(1)}+'),
                  selected: notif.minMagnitude == m,
                  onSelected: (_) => controller.setMinMagnitude(m),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'Siaga mengecek gempa baru dari BMKG secara berkala (sekitar tiap '
            '15 menit). Ini bukan peringatan real-time, dan Android dapat '
            'menundanya saat HP dalam mode hemat baterai.',
            style: text.bodySmall?.copyWith(color: s.onSurfaceVariant),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(44)),
                  onPressed: () async {
                    final msg = await controller.sendTest();
                    if (context.mounted) _toast(context, msg);
                  },
                  child: const Text('Notifikasi uji'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size.fromHeight(44)),
                  onPressed: () async {
                    final msg = await controller.checkNow();
                    if (context.mounted) _toast(context, msg);
                  },
                  child: const Text('Cek sekarang'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
