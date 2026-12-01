import 'package:flutter/material.dart' show ThemeMode;

import '../../domain/models/theme_preference.dart';

/// The bridge from the domain choice to Flutter's [ThemeMode].
///
/// It lives in the UI because [ThemeMode] belongs to Flutter, and the domain
/// cannot import it.
ThemeMode themeModeOf(ThemePreference preference) => switch (preference) {
  ThemePreference.system => ThemeMode.system,
  ThemePreference.light => ThemeMode.light,
  ThemePreference.dark => ThemeMode.dark,
};
