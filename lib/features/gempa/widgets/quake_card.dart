import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_theme.dart';
import '../models/earthquake.dart';
import 'magnitude_badge.dart';

/// Kartu satu gempa di daftar. Ketuk untuk membuka detail.
class QuakeCard extends StatelessWidget {
  const QuakeCard({super.key, required this.quake});
  final Earthquake quake;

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
          onTap: () => context.push('/gempa/detail', extra: quake),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              children: [
                MagnitudeBadge(magnitude: quake.magnitude),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(quake.wilayah,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 4),
                      Text('${quake.tanggalPendek} • ${quake.jamPendek}',
                          style: text.bodySmall
                              ?.copyWith(color: s.onSurfaceVariant)),
                      Text('Kedalaman ${quake.depthKm} km',
                          style: text.bodySmall
                              ?.copyWith(color: s.onSurfaceVariant)),
                    ],
                  ),
                ),
                Icon(Symbols.chevron_right, color: s.outline),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
