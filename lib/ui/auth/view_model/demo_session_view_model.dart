import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../config/demo_link.dart';
import '../../../data/repositories/auth/auth_repository.dart';
import '../../../domain/models/demo_account.dart';
import '../../core/browser_address.dart';

/// Whether the signed-in account is the shared [DemoAccount]. Drives the demo
/// banner on top of every screen.
final class DemoSessionViewModel extends Notifier<bool> {
  @override
  bool build() {
    final auth = ref.watch(authRepositoryProvider);
    final subscription = auth.changes.listen((_) {
      if (ref.mounted) state = DemoAccount.isDemo(auth.signedInEmail);
    });
    ref.onDispose(subscription.cancel);
    return DemoAccount.isDemo(auth.signedInEmail);
  }
}

final demoSessionProvider = NotifierProvider<DemoSessionViewModel, bool>(DemoSessionViewModel.new);

/// The `?demo=1` request of this opening, consumed once.
///
/// Without the "once", signing out of the demo would land on the login screen
/// and sign in as the demo all over again.
final class PendingDemoLaunch extends Notifier<bool> {
  @override
  bool build() => ref.read(demoAutoStartProvider);

  /// Returns whether the demo was still pending, and clears it — here and in
  /// the browser's address, so a reload does not start the demo again.
  bool take() {
    final pending = state;
    state = false;
    if (pending) {
      final address = ref.read(browserAddressProvider);
      address.replace(DemoLink.withoutDemo(address.current));
    }
    return pending;
  }
}

final pendingDemoLaunchProvider = NotifierProvider<PendingDemoLaunch, bool>(PendingDemoLaunch.new);
