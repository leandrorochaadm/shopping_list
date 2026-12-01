import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../settings/view_model/sign_out_view_model.dart';
import '../view_model/demo_session_view_model.dart';

/// Wraps every screen (`MaterialApp.builder`): while the demo account is
/// signed in, a thin strip on top says so, with a way out.
///
/// The strip sits ABOVE the screens, in a Column, so it never covers them. It
/// takes the top safe area (the iPhone notch) for itself and removes it from
/// the screen below, or the AppBar would pad for the notch a second time.
class DemoBannerFrame extends ConsumerWidget {
  const DemoBannerFrame({super.key, required this.child});

  final Widget? child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final screen = child ?? const SizedBox.shrink();
    if (!ref.watch(demoSessionProvider)) return screen;

    return Column(
      children: [
        const DemoBanner(),
        Expanded(
          child: MediaQuery.removePadding(context: context, removeTop: true, child: screen),
        ),
      ],
    );
  }
}

/// The strip itself. Its button signs out, and the router's redirect opens the
/// login screen: this app has no sign-up of its own.
class DemoBanner extends ConsumerWidget {
  const DemoBanner({super.key});

  Future<void> _leave(BuildContext context, WidgetRef ref) async {
    // MaterialApp's messenger is above `builder`, so this context reaches it.
    final messenger = ScaffoldMessenger.maybeOf(context);
    final error = await ref.read(signOutViewModelProvider.notifier).signOut();
    if (error == null) return;
    messenger?.showSnackBar(SnackBar(content: Text(error)));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = Theme.of(context).colorScheme;
    final busy = ref.watch(signOutViewModelProvider);

    return Material(
      color: colors.secondaryContainer,
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.only(left: 16, right: 4),
          child: Row(
            children: [
              Icon(Icons.info_outline, size: 18, color: colors.onSecondaryContainer),
              const SizedBox(width: 8),
              // Both sides may wrap: with a long label and a large font, a
              // button of fixed width would squeeze the sentence into one
              // word per line.
              Expanded(
                flex: 3,
                child: Text(
                  'Demonstração: conta de teste, os dados voltam ao original todo dia.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: colors.onSecondaryContainer),
                ),
              ),
              Flexible(
                flex: 2,
                child: TextButton(
                  onPressed: busy ? null : () => _leave(context, ref),
                  child: const Text('Entrar na minha conta', textAlign: TextAlign.center),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
