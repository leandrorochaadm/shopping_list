import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/services/browser_address/browser_address_platform.dart';

/// The browser's address bar. Not `final`: a test extends it with a spy, the
/// same way [Beep] is.
class BrowserAddress {
  const BrowserAddress();

  /// The current address. On web it is the address bar; elsewhere, nothing useful.
  Uri get current => Uri.base;

  /// Replaces the address in place. Does nothing off the web.
  void replace(Uri address) => replaceBrowserAddress(address);
}

final browserAddressProvider = Provider<BrowserAddress>((ref) => const BrowserAddress());
