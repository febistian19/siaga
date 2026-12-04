import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

const kOnboardingSeen = 'onboarding_seen';
const kThemeMode = 'theme_mode';

/// Di-override di main.dart dengan instance asli.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError('sharedPreferencesProvider belum di-override'),
);

final themeModeProvider =
    NotifierProvider<ThemeModeNotifier, ThemeMode>(ThemeModeNotifier.new);

class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() {
    final v = ref.read(sharedPreferencesProvider).getString(kThemeMode);
    return v == 'dark' ? ThemeMode.dark : ThemeMode.light;
  }

  void setDark(bool dark) {
    state = dark ? ThemeMode.dark : ThemeMode.light;
    ref
        .read(sharedPreferencesProvider)
        .setString(kThemeMode, dark ? 'dark' : 'light');
  }
}
