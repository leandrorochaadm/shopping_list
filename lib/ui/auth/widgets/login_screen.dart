import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tekton_core/tekton_core.dart';

import '../view_model/demo_session_view_model.dart';
import '../view_model/login_view_model.dart';

/// Sign-in, vertically centered: e-mail and password, then the button, then
/// the demo button for a visitor without an account.
///
/// Opened by the `?demo=1` link, it shows a loading message instead of the
/// form and signs in as the demo on its own; the form only shows if that fails.
///
/// The screen has no route here and does not navigate: once the session
/// exists, the router's redirect takes the person out.
class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  static const double _padding = 24;

  late final TextEditingController _email;
  late final TextEditingController _password;

  /// True while the `?demo=1` link is signing in on its own.
  late bool _launchingDemo;

  @override
  void initState() {
    super.initState();
    _email = TextEditingController();
    _password = TextEditingController();
    _launchingDemo = ref.read(pendingDemoLaunchProvider);
    // After the first frame: changing a provider while the tree builds throws.
    if (_launchingDemo) WidgetsBinding.instance.addPostFrameCallback((_) => _autoStartDemo());
  }

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit(BuildContext context) async {
    // Captured BEFORE the await: after it, this context may be gone.
    final messenger = ScaffoldMessenger.of(context);
    final error = await ref.read(loginViewModelProvider.notifier).signIn(email: _email.text, password: _password.text);
    if (!mounted || error == null) return;
    messenger.showSnackBar(SnackBar(content: Text(error)));
  }

  Future<void> _tryDemo(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final error = await ref.read(loginViewModelProvider.notifier).signInAsDemo();
    if (!mounted || error == null) return;
    messenger.showSnackBar(SnackBar(content: Text(error)));
  }

  Future<void> _autoStartDemo() async {
    if (!mounted) return;
    if (!ref.read(pendingDemoLaunchProvider.notifier).take()) return;
    // The messenger belongs to MaterialApp, an ancestor of this State's context.
    final messenger = ScaffoldMessenger.of(context);
    final error = await ref.read(loginViewModelProvider.notifier).signInAsDemo();
    if (!mounted || error == null) return;
    setState(() => _launchingDemo = false);
    messenger.showSnackBar(SnackBar(content: Text(error)));
  }

  @override
  Widget build(BuildContext context) {
    final busy = ref.watch(loginViewModelProvider);

    if (_launchingDemo) {
      return const Scaffold(
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [CircularProgressIndicator(), SizedBox(height: 16), Text('Abrindo a demonstração...')],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Lista de compras')),
      // A Builder so the SnackBar finds a context BELOW the Scaffold.
      // Centered in the space the body has. With the keyboard up the Scaffold
      // shrinks that space, so the form re-centers ABOVE the keyboard instead
      // of falling under it (exception 3 of `.claude/rules/ui-conventions.md`).
      // The min height is what gives the Column room to center in; the scroll
      // view still lets a 200% font scroll.
      body: Builder(
        builder: (context) => LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(_padding),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: (constraints.maxHeight - _padding * 2).clamp(0, double.infinity),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AppTextField(
                    controller: _email,
                    hintText: 'E-mail',
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.none,
                    autofocus: true,
                    enabled: !busy,
                  ),
                  const SizedBox(height: 16),
                  // AppTextField has no `obscureText`, and a password must never
                  // show on screen: this one field is a plain TextField dressed
                  // like it (filled, label always floating).
                  TextField(
                    controller: _password,
                    enabled: !busy,
                    obscureText: true,
                    autocorrect: false,
                    enableSuggestions: false,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _submit(context),
                    decoration: const InputDecoration(
                      labelText: 'Senha',
                      floatingLabelBehavior: FloatingLabelBehavior.always,
                      filled: true,
                    ),
                  ),
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: busy ? null : () => _submit(context),
                    child: Text(busy ? 'Entrando...' : 'Entrar'),
                  ),
                  const SizedBox(height: 12),
                  OutlinedButton(
                    onPressed: busy ? null : () => _tryDemo(context),
                    child: const Text('Testar sem criar conta'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
