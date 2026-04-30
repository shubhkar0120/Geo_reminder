// ─────────────────────────────────────────────────────────────────────────────
// app.dart
// Root widget: wraps the app with BLoC providers, theme, and GoRouter.
// ─────────────────────────────────────────────────────────────────────────────

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/dark_theme.dart';
import 'main.dart';
import 'presentation/blocs/reminder/reminder_bloc.dart';
import 'presentation/blocs/map/map_bloc.dart';
import 'presentation/blocs/theme/theme_cubit.dart';

/// Root widget of GeoRemind.
///
/// Provides:
///  - [ThemeCubit] (theme toggle, light/dark)
///  - [ReminderBloc] (all reminder CRUD state)
///  - [MapBloc]      (map markers & picker state)
class GeoRemindApp extends StatefulWidget {
  const GeoRemindApp({super.key});

  @override
  State<GeoRemindApp> createState() => _GeoRemindAppState();
}

class _GeoRemindAppState extends State<GeoRemindApp> {
  late final ThemeCubit _themeCubit;

  @override
  void initState() {
    super.initState();
    _themeCubit = sl<ThemeCubit>();
    // Load persisted theme preference asynchronously.
    _themeCubit.loadTheme();
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<ThemeCubit>.value(value: _themeCubit),
        BlocProvider<ReminderBloc>(create: (_) => sl<ReminderBloc>()),
        BlocProvider<MapBloc>(create: (_) => sl<MapBloc>()),
      ],
      child: BlocBuilder<ThemeCubit, ThemeMode>(
        builder: (context, themeMode) {
          return MaterialApp.router(
            // App identity
            title: 'GeoRemind',
            debugShowCheckedModeBanner: false,

            // Material 3 themes
            theme:      buildLightTheme(),
            darkTheme:  buildDarkTheme(),
            themeMode:  themeMode,

            // GoRouter
            routerConfig: appRouter,
          );
        },
      ),
    );
  }
}
