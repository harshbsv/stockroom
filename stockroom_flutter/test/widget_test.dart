import 'fake_dashboard.dart';
import 'fake_reports.dart';
import 'fake_sales.dart';
import 'fake_inventory.dart';
import 'fake_products.dart';
import 'package:stockroom/features/shell/shell_view_model.dart';
// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:stockroom/features/session/auth_repository.dart';
import 'package:stockroom/features/session/auth_view_model.dart';
import 'package:stockroom/main.dart';

class FakeAuth implements AuthRepository {
  String role = "manager";
  int submissions = 0;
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
    submissions++;
    if (failure == AuthFailure.credentials) throw AuthFailure.credentials;
    changes.value = 'member';
  }

  @override
  Future<Member> currentMember() async {
    if (failure != null) throw failure!;
    return (id: 1, workspace: 'Cedar', role: role);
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
    await tester.pumpWidget(
      StockroomApp(
        reports: fakeReports(),
        dashboard: fakeDashboard(),
        sales: fakeSales(),
        inventory: fakeInventory(),
        products: FakeProducts(),
        repository: repo,
      ),
    );
    await tester.pumpAndSettle();
    Future<void> tap(String text) async {
      await tester.tap(find.text(text));
      await tester.pumpAndSettle();
    }

    await tester.enterText(
      find.byType(TextFormField).first,
      'user@example.com',
    );
    await tester.enterText(find.byType(TextFormField).last, 'test');
    await tap('Sign in');
    expect(find.text('Incorrect email or password.'), findsOneWidget);
    repo.failure = AuthFailure.denied;
    await tester.enterText(
      find.byType(TextFormField).first,
      'user@example.com',
    );
    await tester.enterText(find.byType(TextFormField).last, 'test');
    await tap('Sign in');
    expect(find.textContaining('do not have access'), findsOneWidget);
    expect(find.text('Cedar'), findsNothing);
    repo.failure = null;
    await tap('Retry');
    expect(find.text('Cedar'), findsWidgets);
    await tester.tap(find.byTooltip('Account menu'));
    await tester.pumpAndSettle();
    await tap('Sign out');
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Cedar'), findsNothing);
  });
  test('staff deep links cannot select manager sections', () {
    final model = ShellViewModel((id: 2, workspace: 'Cedar', role: 'staff'));
    addTearDown(model.dispose);
    for (final path in ['/reports', '/inventory', '/unknown']) {
      model.open('/sales');
      expect(model.current, Destination.sales);
      model.open(path);
      expect(model.current, Destination.overview);
    }
    expect(model.destinations.map((d) => d.name), [
      'overview',
      'products',
      'sales',
      'settings',
    ]);
  });

  for (final width in [360, 768, 1280, 1440]) {
    for (final role in ['manager', 'staff']) {
      testWidgets('$role layout and navigation at $width', (tester) async {
        tester.view.devicePixelRatio = 1;
        tester.view.physicalSize = Size(width.toDouble(), 800);
        addTearDown(tester.view.reset);
        final repo = FakeAuth()..role = role;
        repo.changes.value = 'restored';
        await tester.pumpWidget(
          StockroomApp(
            reports: fakeReports(),
            dashboard: fakeDashboard(),
            sales: fakeSales(),
            inventory: fakeInventory(),
            products: FakeProducts(),
            repository: repo,
          ),
        );
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
        if (width == 360) {
          await tester.tap(find.byType(DrawerButton));
          await tester.pumpAndSettle();
          expect(find.byType(Drawer), findsOneWidget);
        }
        expect(
          find.text('Reports'),
          role == 'staff' ? findsNothing : findsWidgets,
        );
        expect(
          find.text('Inventory'),
          role == 'staff' ? findsNothing : findsWidgets,
        );
        if (width == 360) {
          await tester.tap(
            find.descendant(
              of: find.byType(Drawer),
              matching: find.text('Sales'),
            ),
          );
        } else if (width == 768) {
          expect(find.byType(NavigationRail), findsOneWidget);
          await tester.tap(find.byTooltip('Sales').first);
        } else {
          await tester.tap(find.widgetWithText(ListTile, 'Sales'));
        }
        await tester.pumpAndSettle();
        expect(find.text('New sale'), findsOneWidget);
        expect(tester.takeException(), isNull);
        repo.changes.value = null;
        await tester.pumpAndSettle();
        expect(find.text('Sign in'), findsOneWidget);
        expect(find.text('Cedar'), findsNothing);
        expect(tester.takeException(), isNull);
      });
    }
  }

  testWidgets('empty form stays on sign in', (tester) async {
    await tester.pumpWidget(
      StockroomApp(
        reports: fakeReports(),
        dashboard: fakeDashboard(),
        sales: fakeSales(),
        inventory: fakeInventory(),
        products: FakeProducts(),
        repository: FakeAuth(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);
  });
  test('ignore duplicate submissions while sign-in is pending', () async {
    final repo = FakeAuth();
    final vm = AuthViewModel(repo);
    addTearDown(vm.dispose);
    await vm.initialize();
    await Future.wait([
      vm.signIn('user@example.com', 'test'),
      vm.signIn('user@example.com', 'test'),
    ]);
    expect(repo.submissions, 1);
    expect(vm.state, AuthState.authenticated);
  });

  testWidgets('expiry closes an open account menu', (tester) async {
    final repo = FakeAuth();
    repo.changes.value = 'restored';
    await tester.pumpWidget(
      StockroomApp(
        reports: fakeReports(),
        dashboard: fakeDashboard(),
        sales: fakeSales(),
        inventory: fakeInventory(),
        products: FakeProducts(),
        repository: repo,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Account menu'));
    await tester.pumpAndSettle();
    expect(find.text('Sign out'), findsOneWidget);
    repo.changes.value = null;
    await tester.pumpAndSettle();
    expect(find.text('Sign out'), findsNothing);
    expect(find.text('Sign in'), findsOneWidget);
  });
}
