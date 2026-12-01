import '../../../domain/models/theme_preference.dart';
import 'theme_preference_repository.dart';

/// In-memory fake for `overridesLocal` and tests. No latency: the theme must
/// not flash. Not `final`, so tests can extend it.
class ThemePreferenceRepositoryLocal implements ThemePreferenceRepository {
  ThemePreferenceRepositoryLocal({ThemePreference initial = ThemePreference.system}) : _current = initial;

  ThemePreference _current;

  @override
  ThemePreference readNow() => _current;

  @override
  Future<void> save(ThemePreference preference) async {
    _current = preference;
  }
}
