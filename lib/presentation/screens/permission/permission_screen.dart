// ─────────────────────────────────────────────────────────────────────────────
// permission_screen.dart
// Shown when location permissions are not yet granted.
// Explains why the app needs them and provides a request button.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/permission_utils.dart';
import '../../../core/widgets/custom_button.dart';

class PermissionScreen extends StatefulWidget {
  const PermissionScreen({super.key});

  @override
  State<PermissionScreen> createState() => _PermissionScreenState();
}

class _PermissionScreenState extends State<PermissionScreen> {
  bool _requesting = false;

  Future<void> _requestPermission() async {
    setState(() => _requesting = true);
    try {
      final foreground = await PermissionUtils.requestLocationPermission();
      if (!foreground) {
        _showDeniedMessage();
        return;
      }
      final background = await PermissionUtils.requestBackgroundLocationPermission();
      await PermissionUtils.requestNotificationPermission();

      if (!mounted) return;
      if (foreground && background) {
        context.go('/home');
      } else {
        _showDeniedMessage();
      }
    } finally {
      if (mounted) setState(() => _requesting = false);
    }
  }

  void _showDeniedMessage() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: const Text(AppStrings.permissionDenied),
        action: SnackBarAction(
          label: 'Settings',
          onPressed: PermissionUtils.openSettings,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme  = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Illustration
              FadeInDown(
                duration: const Duration(milliseconds: 600),
                child: Container(
                  width: 180,
                  height: 180,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(
                      colors: [
                        AppColors.seedColor.withAlpha(40),
                        AppColors.seedColor.withAlpha(10),
                      ],
                    ),
                  ),
                  child: const Icon(
                    Icons.location_on_rounded,
                    size: 90,
                    color: AppColors.seedColor,
                  ),
                ),
              ),

              const SizedBox(height: 40),

              // Title
              FadeInUp(
                delay: const Duration(milliseconds: 200),
                child: Text(
                  AppStrings.permissionTitle,
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: 16),

              // Body text
              FadeInUp(
                delay: const Duration(milliseconds: 350),
                child: Text(
                  AppStrings.permissionBody,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: scheme.onSurfaceVariant,
                    height: 1.6,
                  ),
                  textAlign: TextAlign.center,
                ),
              ),

              const SizedBox(height: 48),

              // Allow button
              FadeInUp(
                delay: const Duration(milliseconds: 500),
                child: CustomButton(
                  label:     AppStrings.allowLocation,
                  icon:      Icons.location_on_rounded,
                  onPressed: _requestPermission,
                  isLoading: _requesting,
                ),
              ),

              const SizedBox(height: 16),

              // Skip for now
              TextButton(
                onPressed: () => context.go('/home'),
                child: Text(
                  'Skip for now',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
