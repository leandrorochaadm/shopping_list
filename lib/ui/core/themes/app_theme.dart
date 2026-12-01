import 'package:flutter/material.dart';
import 'package:tekton_core/tekton_core.dart' as ui;

/// The house theme, "Financeiro sóbrio", which lives in `tekton_core`, light and
/// dark. The app defines no color of its own: it only hands the package theme to
/// the `MaterialApp`s.
///
/// The package theme also guarantees the 48px tap targets (`tecnico §7.5`), via
/// `materialTapTargetSize: padded`.
abstract final class AppTheme {
  static final ThemeData light = ui.AppTheme.light;
  static final ThemeData dark = ui.AppTheme.dark;
}
