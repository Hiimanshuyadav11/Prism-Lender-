import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/palette.dart';
import '../router/app_router.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _pulse = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 2),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _pulse.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  Future<void> _boot() async {
    await Future<void>.delayed(const Duration(milliseconds: 1500));
    if (!mounted) return;
    final next = await resolveInitialLocation(ref);
    if (!mounted) return;
    context.go(next);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: PrismPalette.background,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            ScaleTransition(
              scale: Tween<double>(begin: 1, end: 1.05).animate(
                CurvedAnimation(parent: _pulse, curve: Curves.easeInOut),
              ),
              child: Container(
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  color: PrismPalette.surface,
                  shape: BoxShape.circle,
                  boxShadow: [
                    BoxShadow(
                      color: PrismPalette.primary.withValues(alpha: 0.35),
                      blurRadius: 24,
                    ),
                  ],
                ),
                child: const Icon(Icons.graphic_eq_rounded, size: 72, color: PrismPalette.primary),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              'PRISM LENDER',
              style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: PrismPalette.secondary,
                  ),
            ),
            const SizedBox(height: 8),
            Text(
              "Powering Credit for India's Merchants",
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: PrismPalette.secondary.withValues(alpha: 0.8)),
            ),
            const SizedBox(height: 48),
            const LinearProgressIndicator(
              backgroundColor: PrismPalette.background,
              color: PrismPalette.primary,
              minHeight: 4,
            ),
          ],
        ),
      ),
    );
  }
}
