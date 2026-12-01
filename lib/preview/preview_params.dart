import 'package:flutter/material.dart';

import 'preview_screen.dart';

/// URL query parameters read by the dev preview (`lib/main_preview.dart`).
abstract final class PreviewParam {
  static const screen = 'screen';
  static const theme = 'theme';
  static const platform = 'platform';
  static const scale = 'scale';
  static const motion = 'motion';
}

enum PreviewTheme {
  light('light', ThemeMode.light),
  dark('dark', ThemeMode.dark);

  const PreviewTheme(this.apiValue, this.mode);

  final String apiValue;
  final ThemeMode mode;

  static PreviewTheme fromApi(String? raw) => values.firstWhere((v) => v.apiValue == raw, orElse: () => light);
}

enum PreviewPlatform {
  android('android', TargetPlatform.android),
  ios('ios', TargetPlatform.iOS);

  const PreviewPlatform(this.apiValue, this.target);

  final String apiValue;
  final TargetPlatform target;

  static PreviewPlatform fromApi(String? raw) => values.firstWhere((v) => v.apiValue == raw, orElse: () => android);
}

enum PreviewScale {
  /// Keeps the browser's font scale.
  system('system', null),

  /// Android 14 maximum: 200%.
  huge('huge', 2.0);

  const PreviewScale(this.apiValue, this.factor);

  final String apiValue;
  final double? factor;

  static PreviewScale fromApi(String? raw) => values.firstWhere((v) => v.apiValue == raw, orElse: () => system);
}

/// `reduced` turns "reduce motion" on, so screenshots never catch a screen mid-animation.
enum PreviewMotion {
  normal('normal'),
  reduced('reduced');

  const PreviewMotion(this.apiValue);

  final String apiValue;

  static PreviewMotion fromApi(String? raw) => values.firstWhere((v) => v.apiValue == raw, orElse: () => normal);
}

@immutable
class PreviewParams {
  const PreviewParams({
    required this.screen,
    required this.theme,
    required this.platform,
    required this.scale,
    required this.motion,
  });

  factory PreviewParams.fromQuery(Map<String, String> query) => PreviewParams(
    screen: PreviewScreen.fromApi(query[PreviewParam.screen]),
    theme: PreviewTheme.fromApi(query[PreviewParam.theme]),
    platform: PreviewPlatform.fromApi(query[PreviewParam.platform]),
    scale: PreviewScale.fromApi(query[PreviewParam.scale]),
    motion: PreviewMotion.fromApi(query[PreviewParam.motion]),
  );

  final PreviewScreen screen;
  final PreviewTheme theme;
  final PreviewPlatform platform;
  final PreviewScale scale;
  final PreviewMotion motion;
}
