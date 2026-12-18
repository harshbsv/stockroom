// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../features/session/auth_repository.dart';
import '../features/session/auth_view_model.dart';

class SignInScreen extends StatefulWidget {
  final AuthRepository repository;
  const SignInScreen({super.key, required this.repository});
  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen>
    with WidgetsBindingObserver {
  late final AuthViewModel model;
  final email = TextEditingController();
  final password = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    model = AuthViewModel(widget.repository)..initialize();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        model.state == AuthState.authenticated) {
      model.initialize();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    model.dispose();
    email.dispose();
    password.dispose();
    super.dispose();
  }

  void submit() {
    final secret = password.text;
    password.clear();
    model.signIn(email.text, secret);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 380),
            child: ListenableBuilder(
              listenable: model,
              builder: (context, _) {
                final member = model.member;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.inventory_2_outlined,
                      size: 40,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      'Stockroom',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 24),
                    if (model.message case final message?) ...[
                      Semantics(
                        liveRegion: true,
                        child: Text(message, textAlign: TextAlign.center),
                      ),
                      const SizedBox(height: 16),
                    ],
                    if (model.state == AuthState.signedOut) ...[
                      TextField(
                        controller: email,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autofillHints: const [AutofillHints.username],
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: password,
                        obscureText: true,
                        autocorrect: false,
                        enableSuggestions: false,
                        autofillHints: const [AutofillHints.password],
                        onSubmitted: (_) => submit(),
                        decoration: const InputDecoration(
                          labelText: 'Password',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 20),
                      FilledButton(
                        onPressed: submit,
                        child: const Text('Sign in'),
                      ),
                    ] else if (member != null) ...[
                      Text(
                        member.workspace,
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      Text(
                        'Signed in as ${member.role}',
                        textAlign: TextAlign.center,
                      ),
                    ] else if (model.state == AuthState.error ||
                        model.state == AuthState.denied)
                      FilledButton(
                        onPressed: model.retry,
                        child: const Text('Retry'),
                      )
                    else
                      const Center(child: CircularProgressIndicator()),
                    if (member != null ||
                        model.state == AuthState.denied ||
                        model.state == AuthState.error)
                      TextButton(
                        onPressed: model.signOut,
                        child: const Text('Sign out'),
                      ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    ),
  );
}
