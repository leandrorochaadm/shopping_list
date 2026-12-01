/// The theme the device chose: follow the phone, or force light or dark.
///
/// Only this enum knows the spelling that is stored on the device.
enum ThemePreference {
  system('system'),
  light('light'),
  dark('dark');

  const ThemePreference(this.apiValue);

  final String apiValue;

  /// `null` is a device that never chose, and an unknown text comes from a
  /// newer version or a damaged box: both follow the phone, so the screen
  /// keeps working.
  static ThemePreference fromApi(String? raw) {
    for (final preference in values) {
      if (preference.apiValue == raw) return preference;
    }
    return ThemePreference.system;
  }
}
