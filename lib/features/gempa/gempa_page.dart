import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../shared/widgets/async_states.dart';
import '../../shared/widgets/page_header.dart';
import 'gempa_providers.dart';
import 'models/earthquake.dart';
import 'widgets/quake_card.dart';

class GempaPage extends StatelessWidget {
  /// 0 = Terbaru, 1 = M 5.0+, 2 = Dirasakan
  const GempaPage({super.key, this.initialTab = 0});
  final int initialTab;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return SafeArea(
      child: DefaultTabController(
        // key: tab awal yang berbeda membuat TabController dibuat ulang.
        key: ValueKey(initialTab),
        initialIndex: initialTab < 0 ? 0 : (initialTab > 2 ? 2 : initialTab),
        length: 3,
        child: Column(
          children: [
            const PageHeader(title: 'Gempa'),
            TabBar(
              labelColor: s.primary,
              unselectedLabelColor: s.onSurfaceVariant,
              indicatorColor: s.primary,
              dividerColor: s.outlineVariant,
              labelStyle: const TextStyle(fontWeight: FontWeight.w700),
              tabs: const [
                Tab(text: 'Terbaru'),
                Tab(text: 'M 5.0+'),
                Tab(text: 'Dirasakan'),
              ],
            ),
            Expanded(
              child: TabBarView(
                children: [
                  _QuakeList(provider: recentQuakesProvider),
                  _QuakeList(provider: m5QuakesProvider),
                  _QuakeList(provider: feltQuakesProvider),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuakeList extends ConsumerWidget {
  const _QuakeList({required this.provider});
  final FutureProvider<List<Earthquake>> provider;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final async = ref.watch(provider);

    return async.when(
      loading: () => const LoadingView(),
      error: (_, __) => ErrorView(
        message: 'Gagal memuat data gempa. Periksa koneksi internetmu.',
        onRetry: () => ref.invalidate(provider),
      ),
      data: (list) => RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(provider);
          await ref.read(provider.future);
        },
        child: list.isEmpty
            ? ListView(
                physics: const AlwaysScrollableScrollPhysics(),
                children: const [
                  SizedBox(height: 160),
                  Center(child: Text('Belum ada data gempa.')),
                ],
              )
            : ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
                itemCount: list.length + 2, // + petunjuk di atas, + sumber di bawah
                itemBuilder: (context, i) {
                  if (i == 0) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        children: [
                          Icon(Symbols.refresh, size: 16, color: s.outline),
                          const SizedBox(width: 6),
                          Text('Tarik ke bawah untuk memperbarui data',
                              style: text.bodySmall
                                  ?.copyWith(color: s.onSurfaceVariant)),
                        ],
                      ),
                    );
                  }
                  if (i == list.length + 1) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 12),
                      child: Center(
                        child: Text('SUMBER: BMKG',
                            style: text.labelSmall?.copyWith(
                                color: s.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.2)),
                      ),
                    );
                  }
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: QuakeCard(quake: list[i - 1]),
                  );
                },
              ),
      ),
    );
  }
}
