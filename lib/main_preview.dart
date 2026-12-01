import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'preview/preview_app.dart';
import 'preview/preview_overrides.dart';
import 'preview/preview_params.dart';

/// Dev-only entry point: `flutter run -d chrome -t lib/main_preview.dart`, then
/// `?screen=home&theme=dark&platform=ios&scale=huge&motion=reduced`. Never part of the release build.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('pt_BR');
  final params = PreviewParams.fromQuery(Uri.base.queryParameters);
  runApp(
    ProviderScope(
      overrides: previewOverrides,
      child: PreviewApp(params: params),
    ),
  );
}
