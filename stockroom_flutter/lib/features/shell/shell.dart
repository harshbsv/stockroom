// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../../core/design.dart';
import '../sales/cart_view_model.dart';
import '../sales/sales_view.dart';
import '../../core/states.dart';
import 'shell_view_model.dart';
import '../inventory/inventory_repository.dart';
import '../inventory/inventory_view.dart';
import '../products/product_repository.dart';
import '../products/product_list.dart';

extension on Destination {
  IconData get icon => switch (this) {
    Destination.overview => Icons.grid_view_rounded,
    Destination.products => Icons.inventory_2_outlined,
    Destination.inventory => Icons.warehouse_outlined,
    Destination.sales => Icons.shopping_bag_outlined,
    Destination.reports => Icons.bar_chart_rounded,
    Destination.settings => Icons.settings_outlined,
  };
  String get description => switch (this) {
    Destination.products => 'Browse the catalog and stock levels',
    Destination.inventory => 'Receive stock and review movements',
    Destination.sales => 'Record sales and view past orders',
    Destination.reports => 'Review and export sales reports',
    Destination.settings => 'Manage account preferences',
    Destination.overview => 'Explore your workspace',
  };
}

class WorkspaceShell extends StatelessWidget {
  final ShellViewModel model;
  final VoidCallback signOut;
  final ProductRepository products;
  final InventoryRepository inventory;
  final CartViewModel cart;
  const WorkspaceShell({
    super.key,
    required this.model,
    required this.products,
    required this.inventory,
    required this.cart,
    required this.signOut,
  });

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final mobile = width < Design.tablet;
    final desktop = width >= Design.desktop;
    final member = model.member;
    final role = member.role == 'manager' ? 'Manager' : 'Staff';
    final type = Theme.of(context).textTheme;
    final active = model.current;
    void select(Destination d) => model.open(d.path);
    Widget sidebar({bool drawer = false}) => ColoredBox(
      color: Design.navy,
      child: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(
            horizontal: Design.lg,
            vertical: Design.xl,
          ),
          children: [
            const Padding(padding: EdgeInsets.only(left: 8), child: Brand()),
            const SizedBox(height: 40),
            const Padding(
              padding: EdgeInsets.only(left: 12, bottom: 12),
              child: Text(
                'WORKSPACE',
                style: TextStyle(
                  color: Color(0xffadbace),
                  fontSize: 12,
                  letterSpacing: 1.6,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            for (final d in model.destinations) ...[
              if (d == Destination.settings)
                const Divider(height: 40, color: Color(0xff334155)),
              Padding(
                padding: const EdgeInsets.only(bottom: Design.xs),
                child: Material(
                  color: d == active ? Design.teal : Colors.transparent,
                  borderRadius: Design.control,
                  child: ListTile(
                    selected: d == active,
                    selectedColor: Colors.white,
                    textColor: const Color(0xffd7e0ed),
                    iconColor: Design.border,
                    shape: RoundedRectangleBorder(borderRadius: Design.control),
                    focusColor: const Color(0x8063cabe),
                    hoverColor: Colors.white10,
                    leading: Icon(d.icon, size: 21),
                    title: Text(d.label),
                    onTap: () {
                      if (drawer) Navigator.pop(context);
                      select(d);
                    },
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
    return Scaffold(
      drawer: mobile ? Drawer(child: sidebar(drawer: true)) : null,
      body: Row(
        children: [
          if (desktop)
            SizedBox(width: 232, child: sidebar())
          else if (!mobile)
            NavigationRail(
              backgroundColor: Design.navy,
              scrollable: true,
              leading: const Padding(
                padding: EdgeInsets.symmetric(vertical: 20),
                child: Brand(compact: true),
              ),
              indicatorColor: Design.teal,
              selectedIconTheme: const IconThemeData(color: Colors.white),
              unselectedIconTheme: const IconThemeData(color: Design.border),
              selectedIndex: model.destinations.indexOf(active),
              onDestinationSelected: (i) => select(model.destinations[i]),
              destinations: [
                for (final d in model.destinations)
                  NavigationRailDestination(
                    icon: Tooltip(message: d.label, child: Icon(d.icon)),
                    label: Text(d.label),
                  ),
              ],
            ),
          Expanded(
            child: SafeArea(
              child: Column(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: mobile ? 8 : 24,
                      vertical: 10,
                    ),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      border: Border(bottom: BorderSide(color: Design.border)),
                    ),
                    child: Row(
                      children: [
                        if (mobile)
                          const DrawerButton()
                        else
                          const Icon(
                            Icons.storefront_outlined,
                            color: Design.muted,
                            size: 22,
                          ),
                        const SizedBox(width: Design.sm),
                        Expanded(
                          child: Tooltip(
                            message: member.workspace,
                            child: Text(
                              member.workspace,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: type.titleMedium,
                            ),
                          ),
                        ),
                        PopupMenuButton<String>(
                          tooltip: 'Account menu',
                          onSelected: (item) {
                            if (item == "settings") {
                              select(Destination.settings);
                            } else {
                              signOut();
                            }
                          },
                          itemBuilder: (_) => [
                            PopupMenuItem(
                              enabled: false,
                              child: Text('Signed in as $role'),
                            ),
                            const PopupMenuItem(
                              value: "settings",
                              child: Text('Settings'),
                            ),
                            const PopupMenuDivider(),
                            const PopupMenuItem(
                              value: "logout",
                              child: Text('Sign out'),
                            ),
                          ],
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: Row(
                              children: [
                                const CircleAvatar(
                                  radius: 18,
                                  backgroundColor: Design.mint,
                                  child: Icon(
                                    Icons.person_outline,
                                    color: Design.teal,
                                    size: 20,
                                  ),
                                ),
                                const SizedBox(width: Design.sm),
                                Text(role, style: type.labelLarge),
                                const Icon(Icons.expand_more, size: 18),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: ListView(
                      key: ValueKey(active),
                      padding: EdgeInsets.all(mobile ? Design.lg : Design.xxl),
                      children: [
                        Semantics(
                          header: true,
                          child: Text(
                            active.label,
                            style: mobile
                                ? type.headlineMedium
                                : type.headlineLarge,
                          ),
                        ),
                        const SizedBox(height: Design.xl),
                        if (active == Destination.overview)
                          _Overview(model)
                        else if (active == Destination.inventory &&
                            member.role == 'manager')
                          ListenableBuilder(
                            listenable: cart,
                            builder: (context, _) => InventoryView(
                              key: ValueKey((member.id, cart.receipt?.id)),
                              inventory: inventory,
                              products: products,
                              member: member.id,
                            ),
                          )
                        else if (active == Destination.sales)
                          SalesView(cart: cart)
                        else if (active == Destination.products)
                          ListenableBuilder(
                            listenable: cart,
                            builder: (context, _) => ProductList(
                              key: ValueKey(cart.receipt?.id),
                              repository: products,
                              manager: member.role == "manager",
                            ),
                          )
                        else
                          EmptyState(
                            icon: active.icon,
                            title: 'Coming soon',
                            description:
                                'This section is still in development.',
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Overview extends StatelessWidget {
  final ShellViewModel model;
  const _Overview(this.model);
  @override
  Widget build(BuildContext context) {
    final type = Theme.of(context).textTheme;
    return LayoutBuilder(
      builder: (context, box) {
        final wide = box.maxWidth >= 640;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(wide ? Design.xxl : Design.xl),
              decoration: BoxDecoration(
                color: const Color(0xffdef5ef),
                borderRadius: Design.radius,
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'WELCOME TO',
                          style: Design.label.copyWith(color: Design.teal),
                        ),
                        const SizedBox(height: Design.sm),
                        Text(
                          model.member.workspace,
                          style: wide ? type.headlineMedium : type.titleLarge,
                        ),
                        const SizedBox(height: Design.sm),
                        const Text(
                          'Browse your product catalog and check current stock levels.',
                        ),
                      ],
                    ),
                  ),
                  if (wide)
                    const SizedBox(
                      width: 220,
                      height: 120,
                      child: CustomPaint(painter: _Parcels()),
                    ),
                ],
              ),
            ),
            const SizedBox(height: Design.xxl),
            Text('Workspace sections', style: type.titleLarge),
            const SizedBox(height: Design.lg),
            Wrap(
              spacing: Design.lg,
              runSpacing: Design.lg,
              children: [
                for (final d in model.destinations.where(
                  (d) => d != Destination.overview && d != Destination.settings,
                ))
                  SizedBox(
                    width: wide ? (box.maxWidth - Design.lg) / 2 : box.maxWidth,
                    child: Material(
                      color: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: Design.radius,
                        side: const BorderSide(color: Design.border),
                      ),
                      child: InkWell(
                        onTap: () => model.open(d.path),
                        borderRadius: Design.radius,
                        child: Padding(
                          padding: EdgeInsets.all(wide ? Design.xl : Design.lg),
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.all(Design.md),
                                decoration: BoxDecoration(
                                  color: const Color(0xffe6f6f3),
                                  borderRadius: Design.control,
                                ),
                                child: Icon(d.icon, color: Design.teal),
                              ),
                              const SizedBox(width: Design.lg),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(d.label, style: type.titleMedium),
                                    const SizedBox(height: 4),
                                    Text(d.description),
                                  ],
                                ),
                              ),
                              const Icon(
                                Icons.chevron_right,
                                color: Design.muted,
                                size: 20,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ],
        );
      },
    );
  }
}

// Isometric cartons drawn from three faces and a strip of packing tape.
class _Parcels extends CustomPainter {
  const _Parcels();
  @override
  void paint(Canvas canvas, Size size) {
    void box(
      double x,
      double y,
      double scale,
      Color top,
      Color left,
      Color right,
    ) {
      canvas.save();
      canvas.translate(x, y);
      canvas.scale(scale);
      void face(Color color, List<Offset> points) => canvas.drawPath(
        Path()..addPolygon(points, true),
        Paint()..color = color,
      );
      face(top, const [
        Offset(0, 0),
        Offset(40, 18),
        Offset(0, 36),
        Offset(-40, 18),
      ]);
      face(left, const [
        Offset(-40, 18),
        Offset(0, 36),
        Offset(0, 80),
        Offset(-40, 62),
      ]);
      face(right, const [
        Offset(40, 18),
        Offset(0, 36),
        Offset(0, 80),
        Offset(40, 62),
      ]);
      face(Colors.white70, const [
        Offset(15, 7),
        Offset(25, 11),
        Offset(-15, 29),
        Offset(-15, 44),
        Offset(-25, 40),
        Offset(-25, 25),
      ]);
      canvas.restore();
    }

    box(
      112,
      0,
      1.18,
      const Color(0xff5ed4bc),
      const Color(0xff168678),
      const Color(0xff115e59),
    );
    box(
      53,
      48,
      .88,
      const Color(0xff9ae6d6),
      const Color(0xff39b9a3),
      Design.teal,
    );
    box(
      165,
      56,
      .78,
      const Color(0xffffd69a),
      const Color(0xffeaa95f),
      const Color(0xffb86832),
    );
  }

  @override
  bool shouldRepaint(_Parcels old) => false;
}
