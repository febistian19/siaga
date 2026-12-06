import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/prefs.dart';

/// Judul halaman tab: "SIAGA • BMKG", judul besar, dan tombol mode gelap.
class PageHeader extends ConsumerWidget {
  const PageHeader({super.key, required this.title});
  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final isDark = ref.watch(themeModeProvider) == ThemeMode.dark;
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
      child: Row(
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
                Text(title,
                    style: text.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800)),
              ],
            ),
          ),
          IconButton(
            tooltip: isDark ? 'Mode terang' : 'Mode gelap',
            icon: Icon(isDark
                ? Symbols.light_mode
                : Symbols.dark_mode),
            onPressed: () =>
                ref.read(themeModeProvider.notifier).setDark(!isDark),
          ),
        ],
      ),
    );
  }
}
