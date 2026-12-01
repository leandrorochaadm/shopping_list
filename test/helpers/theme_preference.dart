import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:shopping_list/data/repositories/theme_preference/theme_preference_repository.dart';
import 'package:shopping_list/data/repositories/theme_preference/theme_preference_repository_local.dart';
import 'package:shopping_list/domain/models/theme_preference.dart';

/// The theme choice every widget test that mounts the app or settings needs.
Override themePreferenceOverride({ThemePreference initial = ThemePreference.system}) =>
    themePreferenceRepositoryProvider.overrideWith((ref) => ThemePreferenceRepositoryLocal(initial: initial));
