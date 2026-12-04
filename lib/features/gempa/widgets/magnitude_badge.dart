import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';

/// Lencana magnitudo: angka besar dengan warna sesuai tingkat kekuatan.
class MagnitudeBadge extends StatelessWidget {
  const MagnitudeBadge({super.key, required this.magnitude, this.size = 64});
  final double magnitude;
  final double size;

  @override
  Widget build(BuildContext context) {
    final style = magnitudeStyle(magnitude, Theme.of(context).brightness);
    final text = Theme.of(context).textTheme;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: style.background,
        borderRadius: BorderRadius.circular(kRadiusMd),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text('MAG',
              style: text.labelSmall?.copyWith(
                  color: style.foreground.withValues(alpha: 0.85),
                  fontWeight: FontWeight.w700,
                  fontSize: size * 0.15,
                  letterSpacing: 0.6)),
          Text(magnitude.toStringAsFixed(1),
              style: text.titleLarge?.copyWith(
                  color: style.foreground,
                  fontWeight: FontWeight.w800,
                  fontSize: size * 0.38,
                  fontFeatures: const [FontFeature.tabularFigures()])),
        ],
      ),
    );
  }
}
