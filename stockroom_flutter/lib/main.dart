// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'client.dart';
import 'features/reports/reports_repository.dart';
import 'features/dashboard/dashboard_repository.dart';
import 'features/sales/sales_repository.dart';
import 'features/sales/cart_view_model.dart';
import 'features/inventory/inventory_repository.dart';
import 'features/inventory/pending_store.dart'
    if (dart.library.js_interop) 'features/inventory/browser_store.dart'
    show createPendingStore;
import 'features/products/product_repository.dart';
import 'core/design.dart';
import 'core/states.dart';
import 'features/session/auth_repository.dart';
import 'features/session/auth_view_model.dart';
import 'features/shell/shell_view_model.dart';
import 'features/shell/shell.dart';
import 'screens/sign_in_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final client = await createClient();
  runApp(
    StockroomApp(
      repository: ServerpodAuthRepository(client),
      reports: ReportsRepository(client.report),
      dashboard: DashboardRepository(client.dashboard),
      sales: SalesRepository(client.sale, createPendingStore(client.host)),
      inventory: InventoryRepository(
        client.stock,
        createPendingStore(client.host),
      ),
      products: ServerpodProductRepository(client),
    ),
  );
}

class StockroomApp extends StatefulWidget {
  final AuthRepository repository;
  final ProductRepository products;
  final InventoryRepository inventory;
  final ReportsRepository reports;
  final DashboardRepository dashboard;
  final SalesRepository sales;
  const StockroomApp({
    super.key,
    required this.products,
    required this.inventory,
    required this.reports,
    required this.dashboard,
    required this.sales,
    required this.repository,
  });
  @override
  State<StockroomApp> createState() => _StockroomAppState();
}

class _StockroomAppState extends State<StockroomApp>
    with WidgetsBindingObserver {
  late final AuthViewModel auth;
  late final _Router router;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    auth = AuthViewModel(widget.repository);
    router = _Router(
      auth,
      widget.products,
      widget.inventory,
      widget.sales,
      widget.dashboard,
      widget.reports,
    );
    auth.initialize();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        auth.state == AuthState.authenticated) {
      auth.initialize();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    router.dispose();
    auth.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MaterialApp.router(
    title: 'Stockroom',
    debugShowCheckedModeBanner: false,
    theme: Design.theme,
    routeInformationParser: _Paths(),
    routerDelegate: router,
  );
}

class _Paths extends RouteInformationParser<String> {
  @override
  Future<String> parseRouteInformation(RouteInformation info) async =>
      info.uri.path;
  @override
  RouteInformation restoreRouteInformation(String configuration) =>
      RouteInformation(uri: Uri(path: configuration));
}

class _Router extends RouterDelegate<String>
    with ChangeNotifier, PopNavigatorRouterDelegateMixin<String> {
  final AuthViewModel auth;
  final ProductRepository products;
  final InventoryRepository inventory;
  final ReportsRepository reports;
  final DashboardRepository dashboard;
  final SalesRepository sales;
  _Router(
    this.auth,
    this.products,
    this.inventory,
    this.sales,
    this.dashboard,
    this.reports,
  ) {
    auth.addListener(_sync);
  }
  @override
  var navigatorKey = GlobalKey<NavigatorState>();
  ShellViewModel? shell;
  CartViewModel? cart;
  String pending = '/overview';

  void _sync() {
    final member = auth.member;
    if (shell != null) {
      // Drop transient routes such as an open account menu on session loss.
      navigatorKey = GlobalKey<NavigatorState>();
      pending = shell!.current.path;
      shell!.dispose();
      shell = null;
    }
    if (member != null) {
      // Revalidating the same session on resume should preserve a draft.
      if (cart?.member != member.id) {
        cart?.dispose();
        cart = CartViewModel(sales, products, member.id);
      }
      shell = ShellViewModel(member)
        ..open(pending)
        ..addListener(notifyListeners);
    } else if (auth.state != AuthState.loading) {
      cart?.dispose();
      cart = null;
      pending = '/overview';
    }
    notifyListeners();
  }

  @override
  void dispose() {
    auth.removeListener(_sync);
    shell?.dispose();
    cart?.dispose();
    super.dispose();
  }

  @override
  String get currentConfiguration =>
      shell?.current.path ??
      (auth.state == AuthState.loading ? pending : '/sign-in');

  @override
  Future<void> setNewRoutePath(String configuration) async {
    if (shell != null) {
      shell!.open(configuration);
    } else if (auth.state == AuthState.loading ||
        auth.state == AuthState.initializing) {
      pending = configuration;
    }
  }

  @override
  Widget build(BuildContext context) => Navigator(
    key: navigatorKey,
    onDidRemovePage: (_) {},
    pages: [
      MaterialPage<void>(
        child: switch (auth.state) {
          AuthState.authenticated => WorkspaceShell(
            model: shell!,
            products: products,
            inventory: inventory,
            dashboard: dashboard,
            reports: reports,
            cart: cart!,
            signOut: auth.signOut,
          ),
          AuthState.initializing ||
          AuthState.loading => const Scaffold(body: LoadingState()),
          _ => SignInScreen(model: auth),
        },
      ),
    ],
  );
}
