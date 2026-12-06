import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/storage/prefs.dart';
import '../../core/theme/app_colors.dart';
import '../auth/auth_providers.dart';

class SplashPage extends ConsumerStatefulWidget {
  const SplashPage({super.key});

  @override
  ConsumerState<SplashPage> createState() => _SplashPageState();
}

class _SplashPageState extends ConsumerState<SplashPage> {
  @override
  void initState() {
    super.initState();
    _next();
  }

  /// Urutan: belum pernah lihat onboarding -> onboarding;
  /// sudah login -> beranda; belum login -> halaman masuk.
  Future<void> _next() async {
    final auth = ref.read(authRepositoryProvider);
    await Future<void>.delayed(const Duration(milliseconds: 2000));
    // Tunggu Firebase selesai memulihkan sesi login terakhir.
    final user = await auth.authStateChanges().first;
    if (!mounted) return;
    final seen =
        ref.read(sharedPreferencesProvider).getBool(kOnboardingSeen) ?? false;
    context.go(!seen ? '/onboarding' : (user != null ? '/home' : '/login'));
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [AppColors.oceanBlue, AppColors.oceanBlueDeep],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: Center(
                  child: TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: const Duration(milliseconds: 700),
                    curve: Curves.easeOut,
                    builder: (context, v, child) => Opacity(
                      opacity: v,
                      child: Transform.scale(scale: 0.9 + 0.1 * v, child: child),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 104,
                          height: 104,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 3),
                          ),
                          child: const Icon(Symbols.monitor_heart,
                              size: 56, color: Colors.white),
                        ),
                        const SizedBox(height: 24),
                        Text('Siaga',
                            style: text.displayMedium?.copyWith(
                                color: Colors.white,
                                fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        Text('Informasi gempa dan cuaca, selalu siap',
                            style: text.bodyMedium
                                ?.copyWith(color: Colors.white70)),
                      ],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(bottom: 24),
                child: Text('DATA: BMKG',
                    style: text.labelSmall?.copyWith(
                        color: Colors.white70,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.2)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
