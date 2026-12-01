import 'package:hive_ce/hive.dart';

import '../../../domain/models/theme_preference.dart';
import 'theme_preference_repository.dart';

/// The real implementation, and it is HIVE — the choice belongs to the
/// device, not to the database.
final class ThemePreferenceRepositoryHive implements ThemePreferenceRepository {
  /// The box arrives already opened by `main`.
  ThemePreferenceRepositoryHive(this._box);

  static const boxName = 'theme_preference';

  /// One box, one row.
  static const _key = 'current';

  final Box<String> _box;

  @override
  ThemePreference readNow() => ThemePreference.fromApi(_box.get(_key));

  @override
  Future<void> save(ThemePreference preference) => _box.put(_key, preference.apiValue);
}
