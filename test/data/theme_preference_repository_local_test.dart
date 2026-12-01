import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_list/data/repositories/theme_preference/theme_preference_repository_local.dart';
import 'package:shopping_list/domain/models/theme_preference.dart';

void main() {
  test('starts at the initial choice and keeps the saved one', () async {
    expect(ThemePreferenceRepositoryLocal().readNow(), ThemePreference.system);

    final repository = ThemePreferenceRepositoryLocal(initial: ThemePreference.dark);
    expect(repository.readNow(), ThemePreference.dark);

    await repository.save(ThemePreference.light);
    expect(repository.readNow(), ThemePreference.light);
  });
}
