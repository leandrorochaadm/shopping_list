import 'package:flutter_riverpod/misc.dart' show Override;

import '../config/dependencies.dart';

/// Providers used by the dev preview and by the UI guard tests: the local repositories (fictional data,
/// no network). Keep them answering right away, or screenshots catch the loading skeleton.
final List<Override> previewOverrides = [...overridesLocal];
