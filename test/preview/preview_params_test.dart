import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shopping_list/preview/preview_params.dart';
import 'package:shopping_list/preview/preview_screen.dart';

void main() {
  test('should read every parameter from the URL', () {
    final params = PreviewParams.fromQuery({
      PreviewParam.theme: 'dark',
      PreviewParam.platform: 'ios',
      PreviewParam.scale: 'huge',
      PreviewParam.motion: 'reduced',
    });
    expect(params.theme.mode, ThemeMode.dark);
    expect(params.platform.target, TargetPlatform.iOS);
    expect(params.scale.factor, 2.0);
    expect(params.motion, PreviewMotion.reduced);
  });

  test('should fall back to the defaults on unknown values', () {
    final params = PreviewParams.fromQuery({PreviewParam.screen: 'nope', PreviewParam.theme: 'blue'});
    expect(params.screen, PreviewScreen.values.first);
    expect(params.theme, PreviewTheme.light);
    expect(params.scale.factor, isNull);
    expect(params.motion, PreviewMotion.normal);
  });
}
