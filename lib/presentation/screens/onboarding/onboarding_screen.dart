// ─────────────────────────────────────────────────────────────────────────────
// onboarding_screen.dart
// 3-slide onboarding shown only on first launch.
// Uses PageView + smooth_page_indicator + skip/next/get-started buttons.
// On completion, writes SharedPreferences flag and routes to Home.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:smooth_page_indicator/smooth_page_indicator.dart';


import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  static const _icons = [
    Icons.add_location_alt_rounded,
    Icons.notifications_active_rounded,
    Icons.tune_rounded,
  ];

  static const _colors = [
    Color(0xFF6200EE),
    Color(0xFF03DAC5),
    Color(0xFFFF6F00),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _complete() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyOnboardingDone, true);
    if (!mounted) return;
    context.go('/home');
  }

  void _nextPage() {
    if (_currentPage < 2) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOutCubic,
      );
    } else {
      _complete();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final isLast = _currentPage == 2;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ── Skip button ─────────────────────────────────────────────
            Align(
              alignment: Alignment.topRight,
              child: TextButton(
                onPressed: _complete,
                child: Text(
                  'Skip',
                  style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            ),

            // ── Page View ───────────────────────────────────────────────
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: 3,
                onPageChanged: (i) => setState(() => _currentPage = i),
                itemBuilder: (_, i) => _OnboardingPage(
                  icon:        _icons[i],
                  iconColor:   _colors[i],
                  title:       AppStrings.onboardingTitles[i],
                  description: AppStrings.onboardingDescriptions[i],
                ),
              ),
            ),

            // ── Dot indicator ───────────────────────────────────────────
            SmoothPageIndicator(
              controller: _controller,
              count: 3,
              effect: ExpandingDotsEffect(
                dotColor:       theme.colorScheme.outlineVariant,
                activeDotColor: theme.colorScheme.primary,
                dotHeight: 8,
                dotWidth:  8,
                expansionFactor: 3,
              ),
            ),

            const SizedBox(height: 32),

            // ── Next / Get Started button ────────────────────────────────
            FadeInUp(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 32),
                child: SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: ElevatedButton(
                    onPressed: _nextPage,
                    child: Text(isLast ? 'Get Started' : 'Next'),
                  ),
                ),
              ),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }
}

/// A single onboarding slide.
class _OnboardingPage extends StatelessWidget {
  const _OnboardingPage({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final Color    iconColor;
  final String   title;
  final String   description;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 32),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icon in gradient circle
          FadeInDown(
            duration: const Duration(milliseconds: 600),
            child: Container(
              width: 150,
              height: 150,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: [iconColor.withAlpha(40), iconColor.withAlpha(10)],
                ),
                border: Border.all(color: iconColor.withAlpha(80), width: 2),
              ),
              child: Icon(icon, size: 72, color: iconColor),
            ),
          ),

          const SizedBox(height: 40),

          FadeInUp(
            delay: const Duration(milliseconds: 200),
            child: Text(
              title,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
              textAlign: TextAlign.center,
            ),
          ),

          const SizedBox(height: 16),

          FadeInUp(
            delay: const Duration(milliseconds: 350),
            child: Text(
              description,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
                height: 1.6,
              ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
