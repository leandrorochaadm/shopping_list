import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repositories/theme_preference/theme_preference_repository.dart';
import '../../../domain/models/theme_preference.dart';
import '../../core/error_translation.dart';

/// The theme choice of this device. The state is the stored preference.
final class ThemePreferenceViewModel extends Notifier<ThemePreference> {
  /// Reentrancy guard: a double tap would otherwise save twice.
  bool _running = false;

  /// Read once and synchronously, so the first screen already opens in the
  /// right theme. A failed read falls back to [ThemePreference.system]: the
  /// theme is polish and must not take the app down.
  @override
  ThemePreference build() {
    try {
      return ref.read(themePreferenceRepositoryProvider).readNow();
    } on Object catch (e, st) {
      debugPrint('[theme preference] $e\n$st');
      return ThemePreference.system;
    }
  }

  /// Saves the choice and returns null, or the pt-BR sentence for the
  /// SnackBar. The state only changes after the save worked.
  Future<String?> choose(ThemePreference preference) async {
    if (_running) return null;
    _running = true;
    try {
      await ref.read(themePreferenceRepositoryProvider).save(preference);
      if (!ref.mounted) return null;
      state = preference;
      return null;
    } on Object catch (e, st) {
      return translateError(e, st, 'salvar a aparência');
    } finally {
      _running = false;
    }
  }
}

final themePreferenceViewModelProvider = NotifierProvider<ThemePreferenceViewModel, ThemePreference>(
  ThemePreferenceViewModel.new,
);
