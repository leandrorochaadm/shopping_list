import 'package:web/web.dart' as web;

/// Rewrites the address bar without loading a page nor adding a history entry.
/// The current history state is kept: the router keeps its own in it.
void replaceBrowserAddress(Uri address) {
  try {
    web.window.history.replaceState(web.window.history.state, '', address.toString());
  } on Object {
    // The address only matters on a reload; failing here must not stop the demo.
  }
}
