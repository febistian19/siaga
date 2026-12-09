import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/storage/prefs.dart';

const _prefsKey = 'tas_siaga_checked';

/// Daftar id barang tas siaga yang sudah dicentang (disimpan di perangkat).
final tasSiagaProvider =
    NotifierProvider<TasSiagaNotifier, Set<String>>(TasSiagaNotifier.new);

class TasSiagaNotifier extends Notifier<Set<String>> {
  @override
  Set<String> build() {
    final saved =
        ref.read(sharedPreferencesProvider).getStringList(_prefsKey) ?? const [];
    return saved.toSet();
  }

  void toggle(String id) {
    final next = {...state};
    if (!next.remove(id)) next.add(id);
    _save(next);
  }

  void reset() => _save(<String>{});

  void _save(Set<String> next) {
    state = next;
    ref.read(sharedPreferencesProvider).setStringList(_prefsKey, next.toList());
  }
}
