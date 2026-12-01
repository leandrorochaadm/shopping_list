import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/repositories/auth/auth_repository.dart';
import '../../../data/repositories/device_user/device_user_repository.dart';
import '../../../domain/models/demo_account.dart';
import '../../../domain/models/device_user.dart';
import '../../core/error_translation.dart';

/// Validates the sign-in form and calls the [AuthRepository].
///
/// The state is `true` while a sign-in is running. Navigation after success is
/// not here: the router's redirect takes the person out of the login screen.
final class LoginViewModel extends Notifier<bool> {
  /// Reentrancy guard: a double tap would otherwise sign in twice.
  bool _running = false;

  @override
  bool build() => false;

  /// Signs in and returns null, or the pt-BR sentence for the SnackBar.
  Future<String?> signIn({required String email, required String password}) => _guarded(() async {
    if (email.trim().isEmpty || password.isEmpty) {
      return 'Preencha o e-mail e a senha.';
    }
    await ref.read(authRepositoryProvider).signIn(email: email.trim(), password: password);
    return null;
  });

  /// Signs in as the shared [DemoAccount] — the "Testar sem criar conta"
  /// button and the `?demo=1` link. Same path and same errors as [signIn].
  Future<String?> signInAsDemo() => _guarded(() async {
    // BEFORE the sign-in: the redirect runs the moment the session changes,
    // and a phone with no label would land on "Quem está usando?". A label
    // already saved is never replaced.
    final devices = ref.read(deviceUserRepositoryProvider);
    if (devices.readNow() == null) {
      await devices.save(DeviceUser(DemoAccount.deviceUserName));
      if (!ref.mounted) return null;
      // The redirect reads this cached provider: see DeviceUserViewModel.save.
      ref.invalidate(storedDeviceUserProvider);
    }
    await ref.read(authRepositoryProvider).signIn(email: DemoAccount.email, password: DemoAccount.password);
    return null;
  });

  Future<String?> _guarded(Future<String?> Function() action) async {
    if (_running) return null;
    _running = true;
    state = true;
    try {
      return await action();
    } on Object catch (e, st) {
      return translateSignInError(e, st);
    } finally {
      _running = false;
      if (ref.mounted) state = false;
    }
  }
}

final loginViewModelProvider = NotifierProvider<LoginViewModel, bool>(LoginViewModel.new);
