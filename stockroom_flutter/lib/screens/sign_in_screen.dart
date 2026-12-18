// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../core/design.dart';
import '../core/states.dart';
import '../features/session/auth_view_model.dart';

class SignInScreen extends StatefulWidget {
  final AuthViewModel model;
  const SignInScreen({super.key, required this.model});
  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final email = TextEditingController(), password = TextEditingController();
  final form = GlobalKey<FormState>();
  bool hidden = true;
  void submit() {
    if (widget.model.state != AuthState.signedOut ||
        !form.currentState!.validate()) {
      return;
    }
    final secret = password.text;
    password.clear();
    widget.model.signIn(email.text, secret);
  }

  @override
  void dispose() {
    email.dispose();
    password.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = widget.model;
    final type = Theme.of(context).textTheme;
    final compact = MediaQuery.sizeOf(context).width < Design.tablet;
    return Scaffold(
      backgroundColor: Design.navy,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: EdgeInsets.all(compact ? Design.lg : Design.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                children: [
                  const Brand(),
                  const SizedBox(height: Design.xl),
                  Container(
                    padding: EdgeInsets.all(compact ? Design.xl : Design.xxl),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: Design.radius,
                    ),
                    child: Form(
                      key: form,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            model.state == AuthState.signedOut
                                ? 'Welcome back'
                                : model.state == AuthState.denied
                                ? 'Access denied'
                                : 'Connection issue',
                            style: type.headlineMedium,
                          ),
                          const SizedBox(height: Design.sm),
                          if (model.message case final message?)
                            ErrorState(
                              message,
                              retry: model.state == AuthState.signedOut
                                  ? null
                                  : model.retry,
                            )
                          else
                            const Text('Sign in to your workspace.'),
                          const SizedBox(height: Design.xl),
                          if (model.state == AuthState.signedOut) ...[
                            TextFormField(
                              controller: email,
                              keyboardType: TextInputType.emailAddress,
                              textInputAction: TextInputAction.next,
                              autofillHints: const [AutofillHints.username],
                              decoration: const InputDecoration(
                                labelText: 'Email',
                              ),
                              validator: (v) =>
                                  RegExp(
                                    r'^[^@\s]+@[^@\s]+$',
                                  ).hasMatch(v!.trim())
                                  ? null
                                  : 'Enter a valid email address.',
                            ),
                            const SizedBox(height: Design.lg),
                            TextFormField(
                              controller: password,
                              obscureText: hidden,
                              autocorrect: false,
                              enableSuggestions: false,
                              onFieldSubmitted: (_) => submit(),
                              autofillHints: const [AutofillHints.password],
                              validator: (v) =>
                                  v!.isEmpty ? 'Enter your password.' : null,
                              decoration: InputDecoration(
                                labelText: 'Password',
                                suffixIcon: IconButton(
                                  tooltip: hidden
                                      ? 'Show password'
                                      : 'Hide password',
                                  icon: Icon(
                                    hidden
                                        ? Icons.visibility_outlined
                                        : Icons.visibility_off_outlined,
                                  ),
                                  onPressed: () =>
                                      setState(() => hidden = !hidden),
                                ),
                              ),
                            ),
                            const SizedBox(height: Design.xl),
                            FilledButton(
                              onPressed: submit,
                              child: const Text('Sign in'),
                            ),
                          ] else
                            TextButton(
                              onPressed: model.signOut,
                              child: const Text('Sign out'),
                            ),
                        ],
                      ),
                    ),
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
