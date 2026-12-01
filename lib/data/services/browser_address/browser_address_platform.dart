/// Which of the two implementations gets compiled: the stub for the Dart VM
/// (tests, Android) and the web one for the browser. Same pattern as `beep/`.
library;

export 'browser_address_stub.dart' if (dart.library.js_interop) 'browser_address_web.dart';
