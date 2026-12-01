import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_list/data/repositories/theme_preference/theme_preference_repository.dart';
import 'package:shopping_list/data/repositories/theme_preference/theme_preference_repository_local.dart';
import 'package:shopping_list/data/services/api_exception.dart';
import 'package:shopping_list/domain/models/theme_preference.dart';
import 'package:shopping_list/ui/settings/view_model/theme_preference_view_model.dart';

class _SpyThemeRepository extends ThemePreferenceRepositoryLocal {
  _SpyThemeRepository({super.initial});

  Object? failNextCall;
  Object? failRead;
  int saveCalls = 0;

  @override
  ThemePreference readNow() {
    final failure = failRead;
    if (failure != null) throw failure;
    return super.readNow();
  }

  @override
  Future<void> save(ThemePreference preference) async {
    saveCalls++;
    final failure = failNextCall;
    failNextCall = null;
    if (failure != null) throw failure;
    return super.save(preference);
  }
}

void main() {
  ProviderContainer makeContainer(_SpyThemeRepository spy) =>
      ProviderContainer.test(overrides: [themePreferenceRepositoryProvider.overrideWith((ref) => spy)]);

  test('starts with the stored preference', () {
    expect(
      makeContainer(_SpyThemeRepository()).read(themePreferenceViewModelProvider),
      ThemePreference.system,
    );
    expect(
      makeContainer(_SpyThemeRepository(initial: ThemePreference.dark)).read(themePreferenceViewModelProvider),
      ThemePreference.dark,
    );
  });

  test('choosing saves and updates the state', () async {
    final spy = _SpyThemeRepository();
    final container = makeContainer(spy);

    final error = await container.read(themePreferenceViewModelProvider.notifier).choose(ThemePreference.dark);

    expect(error, isNull);
    expect(spy.readNow(), ThemePreference.dark);
    expect(spy.saveCalls, 1);
    expect(container.read(themePreferenceViewModelProvider), ThemePreference.dark);
  });

  test('returns the translated sentence and keeps the preference when saving fails', () async {
    final spy = _SpyThemeRepository()..failNextCall = Exception('disk-full');
    final container = makeContainer(spy);

    final error = await container.read(themePreferenceViewModelProvider.notifier).choose(ThemePreference.dark);

    expect(error, 'Não foi possível salvar a aparência. Tente de novo.');
    expect(error, isNot(contains('disk-full')));
    expect(container.read(themePreferenceViewModelProvider), ThemePreference.system);
  });

  test('classifies the failure through AppFailure', () async {
    final spy = _SpyThemeRepository()..failNextCall = NetworkException('offline');
    final container = makeContainer(spy);

    final error = await container.read(themePreferenceViewModelProvider.notifier).choose(ThemePreference.dark);

    expect(error, 'Sem conexão. Verifique a internet e tente de novo.');
  });

  test('ignores the second tap while saving', () async {
    final spy = _SpyThemeRepository();
    final notifier = makeContainer(spy).read(themePreferenceViewModelProvider.notifier);

    final first = notifier.choose(ThemePreference.dark);
    final second = notifier.choose(ThemePreference.light);

    expect(await second, isNull);
    await first;
    expect(spy.saveCalls, 1);
  });

  test('falls back to system when the preference cannot be read', () {
    final noOverride = ProviderContainer.test();
    expect(noOverride.read(themePreferenceViewModelProvider), ThemePreference.system);

    final spy = _SpyThemeRepository(initial: ThemePreference.dark)..failRead = Exception('broken');
    expect(makeContainer(spy).read(themePreferenceViewModelProvider), ThemePreference.system);
  });
}
