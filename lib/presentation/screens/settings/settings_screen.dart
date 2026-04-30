// ─────────────────────────────────────────────────────────────────────────────
// settings_screen.dart
// App settings: dark mode toggle, default radius, notification sound.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../../core/constants/app_constants.dart';
import '../../../core/constants/app_strings.dart';
import '../../../core/utils/location_utils.dart';
import '../../blocs/theme/theme_cubit.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  double _defaultRadius     = AppConstants.defaultRadius;
  bool   _notifSoundEnabled = true;

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _defaultRadius     = prefs.getDouble(AppConstants.keyDefaultRadius) ?? AppConstants.defaultRadius;
      _notifSoundEnabled = prefs.getBool(AppConstants.keyNotifSound) ?? true;
    });
  }

  Future<void> _saveRadius(double v) async {
    setState(() => _defaultRadius = v);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble(AppConstants.keyDefaultRadius, v);
  }

  Future<void> _saveNotifSound(bool v) async {
    setState(() => _notifSoundEnabled = v);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(AppConstants.keyNotifSound, v);
  }

  @override
  Widget build(BuildContext context) {
    final theme     = Theme.of(context);
    final scheme    = theme.colorScheme;
    final isDark    = context.watch<ThemeCubit>().isDark;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ── Appearance ──────────────────────────────────────────────────
        _SectionHeader('Appearance'),
        Card(
          child: SwitchListTile(
            value: isDark,
            onChanged: (_) => context.read<ThemeCubit>().toggleTheme(),
            title: const Text(AppStrings.darkMode),
            subtitle: Text(isDark ? 'Dark theme active' : 'Light theme active'),
            secondary: Icon(
              isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
              color: scheme.primary,
            ),
          ),
        ),

        const SizedBox(height: 16),

        // ── Geofence Defaults ────────────────────────────────────────────
        _SectionHeader('Geofence Defaults'),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(AppStrings.defaultRadius,
                        style: theme.textTheme.titleSmall),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 4),
                      decoration: BoxDecoration(
                        color: scheme.primaryContainer,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        LocationUtils.formatRadius(_defaultRadius),
                        style: TextStyle(
                          color: scheme.onPrimaryContainer,
                          fontWeight: FontWeight.w700,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                Slider(
                  value: _defaultRadius,
                  min: AppConstants.minRadius,
                  max: AppConstants.maxRadius,
                  divisions: AppConstants.radiusDivisions,
                  onChanged: _saveRadius,
                ),
              ],
            ),
          ),
        ),

        const SizedBox(height: 16),

        // ── Notifications ────────────────────────────────────────────────
        _SectionHeader('Notifications'),
        Card(
          child: SwitchListTile(
            value: _notifSoundEnabled,
            onChanged: _saveNotifSound,
            title: const Text(AppStrings.notificationSound),
            subtitle: const Text('Play sound on geofence trigger'),
            secondary: Icon(
              _notifSoundEnabled
                  ? Icons.volume_up_rounded
                  : Icons.volume_off_rounded,
              color: scheme.primary,
            ),
          ),
        ),

        const SizedBox(height: 16),

        // ── About ────────────────────────────────────────────────────────
        _SectionHeader('About'),
        Card(
          child: ListTile(
            leading: Icon(Icons.info_outline_rounded, color: scheme.primary),
            title: const Text(AppStrings.about),
            subtitle: const Text(AppStrings.version),
            trailing: const Icon(Icons.chevron_right_rounded),
          ),
        ),

        const SizedBox(height: 40),
      ],
    );
  }
}

class _SectionHeader extends StatelessWidget {
  const _SectionHeader(this.title);
  final String title;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        title.toUpperCase(),
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: Theme.of(context).colorScheme.primary,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
            ),
      ),
    );
  }
}
