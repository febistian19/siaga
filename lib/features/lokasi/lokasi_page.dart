import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../shared/widgets/async_states.dart';
import 'lokasi_providers.dart';
import 'models/saved_location.dart';
import 'models/wilayah.dart';

class LokasiPage extends ConsumerStatefulWidget {
  const LokasiPage({super.key});

  @override
  ConsumerState<LokasiPage> createState() => _LokasiPageState();
}

class _LokasiPageState extends ConsumerState<LokasiPage> {
  final _search = TextEditingController();
  String _query = '';

  Wilayah? _prov;
  Wilayah? _kab;
  Wilayah? _kec;
  Wilayah? _desa;
  bool _saving = false;

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<Wilayah?> _pick(String title, List<Wilayah> items) {
    final sorted = [...items]..sort((a, b) => a.nama.compareTo(b.nama));
    return showModalBottomSheet<Wilayah>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => _WilayahSheet(title: title, items: sorted),
    );
  }

  /// Mengisi keempat pilihan dari satu kelurahan/desa hasil pencarian.
  void _selectVillage(WilayahIndex index, Wilayah village) {
    final kecKode = WilayahIndex.parentOf(village.kode);
    final kabKode = WilayahIndex.parentOf(kecKode);
    final provKode = WilayahIndex.parentOf(kabKode);
    setState(() {
      _prov = index.byKode(provKode);
      _kab = index.byKode(kabKode);
      _kec = index.byKode(kecKode);
      _desa = village;
      _query = '';
      _search.clear();
    });
    FocusScope.of(context).unfocus();
  }

  Future<void> _save(List<SavedLocation> saved) async {
    final desa = _desa;
    final kec = _kec;
    final kab = _kab;
    final prov = _prov;
    final repo = ref.read(lokasiRepositoryProvider);
    if (desa == null || kec == null || kab == null || prov == null || repo == null) {
      return;
    }
    if (saved.any((l) => l.adm4 == desa.kode)) {
      _toast('Lokasi ini sudah tersimpan.');
      return;
    }
    setState(() => _saving = true);
    try {
      await repo.add(SavedLocation(
        adm4: desa.kode,
        desa: desa.nama,
        kecamatan: kec.nama,
        kotkab: namaRapi(kab.nama),
        provinsi: prov.nama,
        // Lokasi pertama otomatis menjadi lokasi utama.
        isPrimary: saved.isEmpty,
        createdAtMs: DateTime.now().millisecondsSinceEpoch,
      ));
      if (!mounted) return;
      setState(() {
        _prov = null;
        _kab = null;
        _kec = null;
        _desa = null;
      });
      _toast('Lokasi tersimpan.');
    } catch (_) {
      if (mounted) _toast('Gagal menyimpan lokasi. Coba lagi.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _confirmDelete(SavedLocation loc) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Hapus lokasi?'),
        content: Text('${loc.desa} akan dihapus dari daftar lokasi tersimpan.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal')),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Hapus')),
        ],
      ),
    );
    if (ok == true) {
      await ref.read(lokasiRepositoryProvider)?.remove(loc.adm4);
    }
  }

  @override
  Widget build(BuildContext context) {
    final indexAsync = ref.watch(wilayahProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Lokasi Saya')),
      body: indexAsync.when(
        loading: () => const LoadingView(),
        error: (_, __) => ErrorView(
          message: 'Gagal memuat daftar wilayah.',
          onRetry: () => ref.invalidate(wilayahProvider),
        ),
        data: _buildBody,
      ),
    );
  }

  Widget _buildBody(WilayahIndex index) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final saved = ref.watch(savedLocationsProvider).valueOrNull ??
        const <SavedLocation>[];
    final results = index.searchVillages(_query);

    Widget label(String t) => Padding(
          padding: const EdgeInsets.only(top: 20, bottom: 8),
          child: Text(t,
              style: text.labelSmall?.copyWith(
                  color: s.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1)),
        );

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
      children: [
        // Pencarian cepat
        TextField(
          controller: _search,
          textInputAction: TextInputAction.search,
          onChanged: (v) => setState(() => _query = v),
          decoration: InputDecoration(
            hintText: 'Cari kelurahan atau desa',
            prefixIcon: const Icon(Symbols.search),
            suffixIcon: _query.isEmpty
                ? null
                : IconButton(
                    icon: const Icon(Symbols.close),
                    onPressed: () => setState(() {
                      _query = '';
                      _search.clear();
                    }),
                  ),
          ),
        ),
        if (_query.trim().length >= 3) ...[
          const SizedBox(height: 8),
          Container(
            decoration: BoxDecoration(
              color: s.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(kRadiusCard),
              boxShadow: kCardShadow,
            ),
            child: results.isEmpty
                ? const Padding(
                    padding: EdgeInsets.all(16),
                    child: Text('Tidak ada kelurahan atau desa yang cocok.'),
                  )
                : Column(
                    children: [
                      for (final v in results)
                        ListTile(
                          title: Text(v.nama),
                          subtitle: Text(_pathOf(index, v.kode)),
                          onTap: () => _selectVillage(index, v),
                        ),
                    ],
                  ),
          ),
        ],

        label('PILIH WILAYAH'),
        _StepTile(
          title: '1. Provinsi',
          hint: 'Pilih provinsi',
          value: _prov?.nama,
          enabled: true,
          onTap: () async {
            final w = await _pick('Pilih provinsi', index.provinces);
            if (w == null) return;
            setState(() {
              _prov = w;
              _kab = null;
              _kec = null;
              _desa = null;
            });
          },
        ),
        const SizedBox(height: 8),
        _StepTile(
          title: '2. Kota / Kabupaten',
          hint: 'Pilih kota atau kabupaten',
          value: _kab == null ? null : namaRapi(_kab!.nama),
          enabled: _prov != null,
          onTap: () async {
            final w = await _pick(
                'Pilih kota / kabupaten', index.children(_prov!.kode));
            if (w == null) return;
            setState(() {
              _kab = w;
              _kec = null;
              _desa = null;
            });
          },
        ),
        const SizedBox(height: 8),
        _StepTile(
          title: '3. Kecamatan',
          hint: 'Pilih kecamatan',
          value: _kec?.nama,
          enabled: _kab != null,
          onTap: () async {
            final w =
                await _pick('Pilih kecamatan', index.children(_kab!.kode));
            if (w == null) return;
            setState(() {
              _kec = w;
              _desa = null;
            });
          },
        ),
        const SizedBox(height: 8),
        _StepTile(
          title: '4. Kelurahan / Desa',
          hint: 'Pilih kelurahan atau desa',
          value: _desa?.nama,
          enabled: _kec != null,
          onTap: () async {
            final w = await _pick(
                'Pilih kelurahan / desa', index.children(_kec!.kode));
            if (w == null) return;
            setState(() => _desa = w);
          },
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: (_desa == null || _saving) ? null : () => _save(saved),
          child: _saving
              ? const SizedBox(
                  width: 22,
                  height: 22,
                  child: CircularProgressIndicator(
                      strokeWidth: 2.5, color: Colors.white))
              : const Text('Simpan Lokasi'),
        ),

        label('LOKASI TERSIMPAN'),
        if (saved.isEmpty)
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: s.surfaceContainerLowest,
              borderRadius: BorderRadius.circular(kRadiusCard),
              boxShadow: kCardShadow,
            ),
            child: Text(
              'Belum ada lokasi tersimpan. Sementara itu Siaga memakai Gambir, Jakarta Pusat.',
              style: text.bodyMedium?.copyWith(color: s.onSurfaceVariant),
            ),
          )
        else
          for (final loc in saved) ...[
            _SavedTile(
              loc: loc,
              onSetPrimary: () =>
                  ref.read(lokasiRepositoryProvider)?.setPrimary(loc.adm4),
              onDelete: () => _confirmDelete(loc),
            ),
            const SizedBox(height: 8),
          ],

        const SizedBox(height: 16),
        Center(
          child: Text('SUMBER: BMKG',
              style: text.labelSmall?.copyWith(
                  color: s.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2)),
        ),
      ],
    );
  }

  /// "Kec. Gambir, Kota Adm. Jakarta Pusat, DKI Jakarta"
  String _pathOf(WilayahIndex index, String kodeDesa) {
    final kec = WilayahIndex.parentOf(kodeDesa);
    final kab = WilayahIndex.parentOf(kec);
    final prov = WilayahIndex.parentOf(kab);
    return 'Kec. ${index.nameOf(kec)}, ${namaRapi(index.nameOf(kab))}, ${index.nameOf(prov)}';
  }
}

class _StepTile extends StatelessWidget {
  const _StepTile({
    required this.title,
    required this.hint,
    required this.value,
    required this.enabled,
    required this.onTap,
  });

  final String title;
  final String hint;
  final String? value;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final selected = value != null;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(kRadiusCard),
          boxShadow: kCardShadow,
        ),
        child: Material(
          color: s.surfaceContainerLowest,
          borderRadius: BorderRadius.circular(kRadiusCard),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: enabled ? onTap : null,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title,
                            style: text.labelSmall?.copyWith(
                                color: s.onSurfaceVariant,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 0.6)),
                        const SizedBox(height: 2),
                        Text(
                          value ?? hint,
                          style: text.bodyLarge?.copyWith(
                            fontWeight:
                                selected ? FontWeight.w700 : FontWeight.w400,
                            color: selected ? s.onSurface : s.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(selected ? Symbols.check_circle : Symbols.arrow_drop_down,
                      color: selected ? s.primary : s.outline),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SavedTile extends StatelessWidget {
  const _SavedTile({
    required this.loc,
    required this.onSetPrimary,
    required this.onDelete,
  });

  final SavedLocation loc;
  final VoidCallback onSetPrimary;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
      decoration: BoxDecoration(
        color: s.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(kRadiusCard),
        boxShadow: kCardShadow,
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: loc.isPrimary ? 'Lokasi utama' : 'Jadikan lokasi utama',
            icon: Icon(
              Symbols.star,
              fill: loc.isPrimary ? 1 : 0,
              color: loc.isPrimary ? AppColors.warmAmber : s.outline,
            ),
            onPressed: loc.isPrimary ? null : onSetPrimary,
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(loc.desa,
                          overflow: TextOverflow.ellipsis,
                          style: text.titleSmall
                              ?.copyWith(fontWeight: FontWeight.w700)),
                    ),
                    if (loc.isPrimary) ...[
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: s.primaryContainer,
                          borderRadius: BorderRadius.circular(9999),
                        ),
                        child: Text('Lokasi Utama',
                            style: text.labelSmall?.copyWith(
                                color: s.onPrimaryContainer,
                                fontWeight: FontWeight.w700)),
                      ),
                    ],
                  ],
                ),
                Text(loc.subjudul,
                    style: text.bodySmall?.copyWith(color: s.onSurfaceVariant)),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Hapus lokasi',
            icon: Icon(Symbols.delete, color: s.error),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}

/// Daftar pilihan dengan kolom cari (untuk daftar yang panjang).
class _WilayahSheet extends StatefulWidget {
  const _WilayahSheet({required this.title, required this.items});
  final String title;
  final List<Wilayah> items;

  @override
  State<_WilayahSheet> createState() => _WilayahSheetState();
}

class _WilayahSheetState extends State<_WilayahSheet> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final q = _q.trim().toLowerCase();
    final shown = q.isEmpty
        ? widget.items
        : widget.items
            .where((w) => w.nama.toLowerCase().contains(q))
            .toList();

    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: FractionallySizedBox(
        heightFactor: 0.85,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(widget.title,
                  style: text.titleLarge?.copyWith(fontWeight: FontWeight.w800)),
              const SizedBox(height: 12),
              if (widget.items.length > 10) ...[
                TextField(
                  onChanged: (v) => setState(() => _q = v),
                  decoration: const InputDecoration(
                    hintText: 'Cari nama',
                    prefixIcon: Icon(Symbols.search),
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Expanded(
                child: shown.isEmpty
                    ? const Center(child: Text('Tidak ada yang cocok.'))
                    : ListView.builder(
                        itemCount: shown.length,
                        itemBuilder: (context, i) => ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(namaRapi(shown[i].nama)),
                          onTap: () => Navigator.pop(context, shown[i]),
                        ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
