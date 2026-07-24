import 'package:flutter/material.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

/// Persists the user's light/dark choice across restarts. Starts out
/// following the OS (`ThemeMode.system`); the dashboard's toggle then pins
/// an explicit [ThemeMode.light] or [ThemeMode.dark].
class ThemeModeCubit extends HydratedCubit<ThemeMode> {
  ThemeModeCubit() : super(ThemeMode.system);

  /// Drives the dashboard's light/dark switch. The caller resolves the
  /// switch position against the live platform brightness while the stored
  /// value is still `system`, so the first flip always lands on the
  /// opposite of what's currently on screen.
  void setDark(bool isDark) => emit(isDark ? ThemeMode.dark : ThemeMode.light);

  @override
  ThemeMode fromJson(Map<String, dynamic> json) => ThemeMode.values.firstWhere(
        (m) => m.name == json['mode'],
        orElse: () => ThemeMode.system,
      );

  @override
  Map<String, dynamic>? toJson(ThemeMode state) => {'mode': state.name};
}
