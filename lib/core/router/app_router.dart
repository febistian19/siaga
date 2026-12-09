import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/auth_providers.dart';
import '../../features/auth/login_page.dart';
import '../../features/auth/register_page.dart';
import '../../features/beranda/beranda_page.dart';
import '../../features/cuaca/cuaca_page.dart';
import '../../features/gempa/detail_gempa_page.dart';
import '../../features/gempa/gempa_page.dart';
import '../../features/gempa/models/earthquake.dart';
import '../../features/lokasi/lokasi_page.dart';
import '../../features/onboarding/onboarding_page.dart';
import '../../features/profile/profile_page.dart';
import '../../features/profile/tentang_page.dart';
import '../../features/splash/splash_page.dart';
import '../../features/tips/tips_page.dart';
import '../../shell/main_shell.dart';

/// Memberi tahu router setiap kali status login berubah (masuk/keluar),
/// supaya aturan redirect di bawah dievaluasi ulang.
class _AuthRefresh extends ChangeNotifier {
  _AuthRefresh(Stream<dynamic> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }
  late final StreamSubscription<dynamic> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

const _publicRoutes = ['/splash', '/onboarding', '/login', '/register'];

final routerProvider = Provider<GoRouter>((ref) {
  final auth = ref.watch(authRepositoryProvider);
  final refresh = _AuthRefresh(auth.authStateChanges());
  ref.onDispose(refresh.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: refresh,
    redirect: (context, state) {
      final loggedIn = auth.currentUser != null;
      final loc = state.matchedLocation;
      if (!loggedIn && !_publicRoutes.contains(loc)) return '/login';
      if (loggedIn && (loc == '/login' || loc == '/register')) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
      GoRoute(path: '/onboarding', builder: (_, __) => const OnboardingPage()),
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      GoRoute(path: '/register', builder: (_, __) => const RegisterPage()),
      GoRoute(path: '/lokasi', builder: (_, __) => const LokasiPage()),
      GoRoute(path: '/tentang', builder: (_, __) => const TentangPage()),
      GoRoute(path: '/tips', builder: (_, __) => const TipsPage()),
      StatefulShellRoute.indexedStack(
        builder: (_, __, shell) => MainShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(path: '/home', builder: (_, __) => const BerandaPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path: '/gempa',
              builder: (_, state) {
                // /gempa?tab=1 membuka tab M 5.0+ (dipakai menu di Beranda)
                final tab = int.tryParse(state.uri.queryParameters['tab'] ?? '');
                return GempaPage(initialTab: tab ?? 0);
              },
              routes: [
                // Detail tetap di dalam tab Gempa, jadi bilah navigasi terlihat.
                GoRoute(
                  path: 'detail',
                  builder: (_, state) {
                    final quake = state.extra;
                    if (quake is Earthquake) {
                      return DetailGempaPage(quake: quake);
                    }
                    return const GempaPage();
                  },
                ),
              ],
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/cuaca', builder: (_, __) => const CuacaPage()),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(path: '/profil', builder: (_, __) => const ProfilePage()),
          ]),
        ],
      ),
    ],
  );
});
