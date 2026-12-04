import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/storage/prefs.dart';
import '../../core/theme/app_theme.dart';

class _Slide {
  const _Slide(this.image, this.title, this.desc);
  final String image;
  final String title;
  final String desc;
}

const _slides = [
  _Slide(
    'assets/images/onboarding_1.png',
    'Pantau Gempa Terkini',
    'Dapatkan informasi gempa bumi terbaru, magnitudo, dan kedalaman secara resmi dari BMKG.',
  ),
  _Slide(
    'assets/images/onboarding_2.png',
    'Prakiraan Cuaca Lokasimu',
    'Lihat cuaca per tiga jam dan tiga hari ke depan sampai tingkat kelurahan, langsung dari BMKG.',
  ),
  _Slide(
    'assets/images/onboarding_3.png',
    'Simpan Lokasi Favorit',
    'Simpan lokasi yang penting bagi keluargamu, lalu pantau cuaca dan gempa di sekitarnya dengan cepat.',
  ),
];

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    await ref.read(sharedPreferencesProvider).setBool(kOnboardingSeen, true);
    if (mounted) context.go('/login');
  }

  void _next() {
    if (_index == _slides.length - 1) {
      _finish();
    } else {
      _controller.nextPage(
        duration: const Duration(milliseconds: 220),
        curve: const Cubic(0.2, 0, 0, 1),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    final last = _index == _slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('SIAGA • BMKG',
                      style: text.labelSmall?.copyWith(
                          color: s.primary,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2)),
                  TextButton(onPressed: _finish, child: const Text('Lewati')),
                ],
              ),
              Expanded(
                child: PageView.builder(
                  controller: _controller,
                  itemCount: _slides.length,
                  onPageChanged: (i) => setState(() => _index = i),
                  itemBuilder: (context, i) {
                    final slide = _slides[i];
                    return Column(
                      children: [
                        Expanded(
                          child: Center(
                            child: AspectRatio(
                              aspectRatio: 1,
                              child: Container(
                                clipBehavior: Clip.antiAlias,
                                decoration: BoxDecoration(
                                  color: s.surfaceContainerLowest,
                                  borderRadius:
                                      BorderRadius.circular(kRadiusCard),
                                  boxShadow: kCardShadow,
                                ),
                                child: Image.asset(
                                  slide.image,
                                  fit: BoxFit.cover,
                                  cacheWidth: 800,
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),
                        Text(slide.title,
                            textAlign: TextAlign.center,
                            style: text.headlineMedium
                                ?.copyWith(fontWeight: FontWeight.w800)),
                        const SizedBox(height: 8),
                        Text(slide.desc,
                            textAlign: TextAlign.center,
                            style: text.bodyMedium
                                ?.copyWith(color: s.onSurfaceVariant)),
                        const SizedBox(height: 16),
                      ],
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _slides.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    width: i == _index ? 24 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _index ? s.primary : s.outlineVariant,
                      borderRadius: BorderRadius.circular(9999),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: _next,
                child: Text(last ? 'Mulai Sekarang' : 'Lanjut'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
