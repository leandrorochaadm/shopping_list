import 'package:flutter_riverpod/flutter_riverpod.dart';

/// The portfolio link that opens the app straight into the demo account:
/// `https://shopping-list-ci3.pages.dev/?demo=1`.
abstract final class DemoLink {
  static const queryParameter = 'demo';
  static const enabledValue = '1';

  /// Whether the opening address asks for the demo. Read ONCE by `main`, from
  /// `Uri.base`: after the first navigation the router owns the address.
  static bool isRequested(Uri uri) => uri.queryParameters[queryParameter] == enabledValue;

  /// The demo only starts on its own when nobody is signed in: a real session
  /// saved on this device is never replaced by the demo.
  static bool shouldAutoStart({required Uri uri, required bool signedIn}) => !signedIn && isRequested(uri);

  /// [uri] without the demo parameter, everything else kept (other parameters
  /// and the router's `#/...`). Put in the address bar once the demo started,
  /// so a reload after leaving the demo does not enter it again.
  static Uri withoutDemo(Uri uri) {
    final rest = Map.of(uri.queryParametersAll)..remove(queryParameter);
    return Uri(
      scheme: uri.scheme,
      userInfo: uri.userInfo,
      host: uri.host,
      port: uri.hasPort ? uri.port : null,
      path: uri.path,
      queryParameters: rest.isEmpty ? null : rest,
      fragment: uri.hasFragment ? uri.fragment : null,
    );
  }
}

/// Whether this opening should sign in as the demo account on its own.
///
/// Overridden by `main` with [DemoLink.shouldAutoStart]; false everywhere else
/// (tests, the fakes).
final demoAutoStartProvider = Provider<bool>((ref) => false);
