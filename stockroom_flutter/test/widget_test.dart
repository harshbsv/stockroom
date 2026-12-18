// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockroom/features/session/auth_repository.dart';
import 'package:stockroom/features/session/auth_view_model.dart';
import 'package:stockroom/screens/sign_in_screen.dart';

class FakeAuth implements AuthRepository {
  @override
  final ValueNotifier<String?> changes = ValueNotifier<String?>(null);
  @override
  String? get identity => changes.value;
  AuthFailure? failure;
  @override
  Future<void> restore() async {
    if (failure == AuthFailure.unavailable) throw AuthFailure.unavailable;
  }

  @override
  Future<void> signIn(String email, String password) async {
    if (failure == AuthFailure.credentials) throw AuthFailure.credentials;
    changes.value = 'member';
  }

  @override
  Future<Member> currentMember() async {
    if (failure != null) throw failure!;
    return (id: 1, workspace: 'Cedar', role: 'manager');
  }

  @override
  Future<void> signOut() async => changes.value = null;
}

void main() {
  test('restores, retries, handles expiry and detaches listener', () async {
    final repo = FakeAuth()..failure = AuthFailure.unavailable;
    repo.changes.value = 'member';
    final vm = AuthViewModel(repo);
    expect(vm.state, AuthState.initializing);
    final restoring = vm.initialize();
    expect(vm.state, AuthState.loading);
    await restoring;
    expect(vm.state, AuthState.error);
    repo.failure = null;
    await vm.retry();
    expect(vm.state, AuthState.authenticated);
    repo.changes.value = null;
    expect(vm.state, AuthState.signedOut);
    expect(vm.member, isNull);
    vm.dispose();
    repo.changes.value = 'other';
    expect(vm.state, AuthState.signedOut);
  });

  test('disposal during initialization suppresses notification', () async {
    final vm = AuthViewModel(FakeAuth());
    final underway = vm.initialize();
    vm.dispose();
    await underway;
  });

  testWidgets('credentials, denial, retry, protected view and sign out', (
    tester,
  ) async {
    final repo = FakeAuth()..failure = AuthFailure.credentials;
    await tester.pumpWidget(MaterialApp(home: SignInScreen(repository: repo)));
    await tester.pumpAndSettle();
    Future<void> tap(String text) async {
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    await tap('Sign in');
    expect(find.text('Incorrect email or password.'), findsOneWidget);
    repo.failure = AuthFailure.denied;
    await tap('Sign in');
    expect(find.textContaining('do not have access'), findsOneWidget);
    expect(find.text('Cedar'), findsNothing);
    repo.failure = null;
    await tap('Retry');
    expect(find.text('Cedar'), findsOneWidget);
    await tap('Sign out');
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Cedar'), findsNothing);
  });
}
