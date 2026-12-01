import '../../../domain/models/theme_preference.dart';

/// The screen label of each theme choice (pt-BR), kept out of the domain.
extension ThemePreferenceLabel on ThemePreference {
  String get label => switch (this) {
    ThemePreference.system => 'Automático',
    ThemePreference.light => 'Claro',
    ThemePreference.dark => 'Escuro',
  };
}
