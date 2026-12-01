import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/models/theme_preference.dart';

/// Reads and writes the theme the device chose. I/O only.
abstract class ThemePreferenceRepository {
  /// The saved choice, read without awaiting: the ViewModel's `build()` needs
  /// it before the first frame so the app opens in the right theme, with no
  /// flash. The Hive box is opened by `main` before runApp for this reason.
  ThemePreference readNow();

  Future<void> save(ThemePreference preference);
}

/// Overridden in `config/dependencies.dart` — with the fake when there is no
/// backend, with Hive everywhere else.
///
/// Unoverridden it throws, and the throw is an Error: `AppFailure` classifies
/// it as [AppBug], which is exactly what a forgotten override is.
final themePreferenceRepositoryProvider = Provider<ThemePreferenceRepository>(
  (ref) => throw UnimplementedError(
    'themePreferenceRepositoryProvider was not overridden. See '
    'config/dependencies.dart.',
  ),
);
