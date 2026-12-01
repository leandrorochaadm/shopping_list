import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_list/domain/models/theme_preference.dart';

void main() {
  test('reads each stored value back', () {
    expect(ThemePreference.fromApi('system'), ThemePreference.system);
    expect(ThemePreference.fromApi('light'), ThemePreference.light);
    expect(ThemePreference.fromApi('dark'), ThemePreference.dark);
  });

  test('round-trips every value through apiValue', () {
    for (final preference in ThemePreference.values) {
      expect(ThemePreference.fromApi(preference.apiValue), preference);
    }
  });

  test('falls back to system when nothing is stored', () {
    expect(ThemePreference.fromApi(null), ThemePreference.system);
  });

  test('falls back to system on an unknown value', () {
    expect(ThemePreference.fromApi(''), ThemePreference.system);
    expect(ThemePreference.fromApi('sepia'), ThemePreference.system);
    expect(ThemePreference.fromApi('Dark'), ThemePreference.system);
  });
}
