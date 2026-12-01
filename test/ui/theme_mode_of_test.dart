import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_list/domain/models/theme_preference.dart';
import 'package:shopping_list/ui/core/theme_mode_of.dart';
import 'package:shopping_list/ui/settings/widgets/theme_preference_label.dart';

void main() {
  test('maps every preference to its theme mode', () {
    expect(themeModeOf(ThemePreference.system), ThemeMode.system);
    expect(themeModeOf(ThemePreference.light), ThemeMode.light);
    expect(themeModeOf(ThemePreference.dark), ThemeMode.dark);
  });

  test('labels every preference in pt-BR', () {
    expect(ThemePreference.system.label, 'Automático');
    expect(ThemePreference.light.label, 'Claro');
    expect(ThemePreference.dark.label, 'Escuro');
  });
}
