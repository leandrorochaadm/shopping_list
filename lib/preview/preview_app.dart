import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../ui/core/app_locale.dart';
import '../ui/core/themes/app_theme.dart';
import 'preview_params.dart';

/// The app's theme with the platform, theme mode, font scale and motion asked in the URL.
class PreviewApp extends StatefulWidget {
  const PreviewApp({super.key, required this.params});

  final PreviewParams params;

  @override
  State<PreviewApp> createState() => _PreviewAppState();
}

class _PreviewAppState extends State<PreviewApp> {
  // Some screens ask the router whether they can go back, so the screen sits behind a one-route router.
  late final _router = GoRouter(
    routes: [GoRoute(path: '/', builder: (_, _) => widget.params.screen.build())],
  );

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  PreviewParams get params => widget.params;

  @override
  Widget build(BuildContext context) {
    final platform = params.platform.target;
    return MaterialApp.router(
      routerConfig: _router,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light.copyWith(platform: platform),
      darkTheme: AppTheme.dark.copyWith(platform: platform),
      themeMode: params.theme.mode,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: appSupportedLocales,
      locale: ptBrLocale,
      builder: (context, child) {
        final media = MediaQuery.of(context);
        final factor = params.scale.factor;
        return MediaQuery(
          data: media.copyWith(
            textScaler: factor == null ? media.textScaler : TextScaler.linear(factor),
            disableAnimations: media.disableAnimations || params.motion == PreviewMotion.reduced,
          ),
          child: child!,
        );
      },
    );
  }
}
