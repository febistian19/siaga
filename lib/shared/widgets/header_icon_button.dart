import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// Tombol ikon bulat di header (mode gelap, notifikasi), sesuai desain:
/// 40x40, latar kartu, garis tepi tipis, titik amber opsional.
class HeaderIconButton extends StatelessWidget {
  const HeaderIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.tooltip,
    this.showDot = false,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String tooltip;
  final bool showDot;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return Tooltip(
      message: tooltip,
      child: Material(
        color: s.surfaceContainerLowest,
        shape: CircleBorder(
          side: BorderSide(color: s.outlineVariant.withValues(alpha: 0.4)),
        ),
        elevation: 0.5,
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 40,
            height: 40,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(icon, size: 20, color: s.onSurface),
                if (showDot)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(
                        color: AppColors.warmAmber,
                        shape: BoxShape.circle,
                        border: Border.all(
                            color: s.surfaceContainerLowest, width: 2),
                      ),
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
