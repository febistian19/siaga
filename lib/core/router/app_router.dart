import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/onboarding/onboarding_page.dart';
import '../../features/splash/splash_page.dart';

/// Rute sementara untuk langkah 1. Login, Beranda, dan lainnya
/// ditambahkan di langkah-langkah berikutnya.
final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingPage()),
      GoRoute(path: '/login', builder: (_, __) => const _LoginSementara()),
    ],
  );
});

class _LoginSementara extends StatelessWidget {
  const _LoginSementara();

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Padding(
          padding: EdgeInsets.all(32),
          child: Text(
            'Halaman Masuk dibuat di langkah berikutnya.',
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
