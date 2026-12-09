import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_theme.dart';
import 'tas_siaga_controller.dart';
import 'tips_content.dart';

class TipsPage extends StatelessWidget {
  const TipsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Tips Siaga')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
        children: [
          // Peringatan utama
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: s.errorContainer,
              borderRadius: BorderRadius.circular(kRadiusCard),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Icon(Symbols.warning, color: s.onErrorContainer),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'Jika gempa terasa kuat, atau terasa lemah tetapi berlangsung '
                    'lama (lebih dari 20 detik), dan kamu berada di dekat pantai: '
                    'jangan menunggu peringatan resmi. Segera menuju tempat yang '
                    'lebih tinggi.',
                    style: text.bodyMedium?.copyWith(
                        color: s.onErrorContainer, fontWeight: FontWeight.w600),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          for (final section in tipSections) ...[
            _TipSectionCard(section: section),
            const SizedBox(height: 12),
          ],

          const _TasSiagaCard(),
          const SizedBox(height: 12),
          const _NomorDaruratCard(),
          const SizedBox(height: 16),

          Text(
            'Panduan gempa dan tsunami disarikan dari BMKG dan BNPB '
            '(bmkg.go.id dan bnpb.go.id). Tips cuaca bersifat umum. Selalu '
            'ikuti arahan petugas setempat.',
            textAlign: TextAlign.center,
            style: text.bodySmall?.copyWith(color: s.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}

BoxDecoration _cardDecoration(BuildContext context) => BoxDecoration(
      color: Theme.of(context).colorScheme.surfaceContainerLowest,
      borderRadius: BorderRadius.circular(kRadiusCard),
      boxShadow: kCardShadow,
    );

class _IconTile extends StatelessWidget {
  const _IconTile(this.icon);
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: s.primaryContainer.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(kRadiusMd),
      ),
      child: Icon(icon, color: s.primary),
    );
  }
}

class _TipSectionCard extends StatelessWidget {
  const _TipSectionCard({required this.section});
  final TipSection section;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      decoration: _cardDecoration(context),
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: section.expanded,
          shape: const Border(),
          collapsedShape: const Border(),
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          leading: _IconTile(section.icon),
          title: Text(section.title,
              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          subtitle: Text(section.subtitle,
              style: text.bodySmall?.copyWith(color: s.onSurfaceVariant)),
          children: [
            for (final group in section.groups) ...[
              Padding(
                padding: const EdgeInsets.only(top: 8, bottom: 6),
                child: Text(group.heading.toUpperCase(),
                    style: text.labelSmall?.copyWith(
                        color: s.primary,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1)),
              ),
              for (final item in group.items)
                Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(top: 7, right: 10),
                        child: Container(
                          width: 5,
                          height: 5,
                          decoration: BoxDecoration(
                              color: s.outline, shape: BoxShape.circle),
                        ),
                      ),
                      Expanded(
                        child: Text(item,
                            style: text.bodyMedium?.copyWith(height: 1.4)),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TasSiagaCard extends ConsumerWidget {
  const _TasSiagaCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final checked = ref.watch(tasSiagaProvider);
    final done = tasSiagaItems.where((e) => checked.contains(e.id)).length;
    final total = tasSiagaItems.length;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _IconTile(Symbols.backpack),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Tas Siaga',
                        style: text.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    Text('$done dari $total sudah disiapkan',
                        style: text.bodySmall
                            ?.copyWith(color: s.onSurfaceVariant)),
                  ],
                ),
              ),
              if (done > 0)
                TextButton(
                  onPressed: () => ref.read(tasSiagaProvider.notifier).reset(),
                  child: const Text('Reset'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: done / total,
              minHeight: 8,
              backgroundColor: s.outlineVariant,
              color: s.tertiary,
            ),
          ),
          const SizedBox(height: 4),
          for (final item in tasSiagaItems)
            CheckboxListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              controlAffinity: ListTileControlAffinity.leading,
              value: checked.contains(item.id),
              onChanged: (_) =>
                  ref.read(tasSiagaProvider.notifier).toggle(item.id),
              title: Text(
                item.label,
                style: text.bodyMedium?.copyWith(
                  decoration: checked.contains(item.id)
                      ? TextDecoration.lineThrough
                      : null,
                  color: checked.contains(item.id) ? s.outline : s.onSurface,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _NomorDaruratCard extends StatelessWidget {
  const _NomorDaruratCard();

  /// Membuka aplikasi telepon dengan nomor terisi (tidak langsung menelepon).
  /// Jika gagal, nomor disalin ke papan klip.
  Future<void> _dial(BuildContext context, String number) async {
    var ok = false;
    try {
      ok = await launchUrl(Uri(scheme: 'tel', path: number));
    } catch (_) {}
    if (!ok) {
      await Clipboard.setData(ClipboardData(text: number));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content:
                  Text('Tidak bisa membuka telepon. Nomor $number disalin.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      decoration: _cardDecoration(context),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const _IconTile(Symbols.call),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Nomor Darurat',
                        style: text.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700)),
                    Text('Ketuk untuk membuka telepon',
                        style: text.bodySmall
                            ?.copyWith(color: s.onSurfaceVariant)),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          for (final e in emergencyNumbers)
            InkWell(
              borderRadius: BorderRadius.circular(kRadius),
              onTap: () => _dial(context, e.dial ?? e.number),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    SizedBox(
                      width: 84,
                      child: Text(e.number,
                          style: text.titleMedium?.copyWith(
                              color: s.primary, fontWeight: FontWeight.w800)),
                    ),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(e.name,
                              style: text.bodyMedium
                                  ?.copyWith(fontWeight: FontWeight.w700)),
                          Text(e.note,
                              style: text.bodySmall
                                  ?.copyWith(color: s.onSurfaceVariant)),
                        ],
                      ),
                    ),
                    Icon(Symbols.call, size: 20, color: s.outline),
                  ],
                ),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(top: 4, bottom: 8),
            child: Text(
              'Layanan 112 dapat dihubungi tanpa pulsa. Cakupan tiap nomor dapat '
              'berbeda antar daerah.',
              style: text.bodySmall?.copyWith(color: s.onSurfaceVariant),
            ),
          ),
        ],
      ),
    );
  }
}
