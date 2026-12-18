// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../../core/design.dart';
import '../../core/states.dart';
import '../inventory/inventory_history_view_model.dart'
    show indiaOffset, storeMidnightUtc;
import '../inventory/product_picker.dart';
import '../products/product_form_view_model.dart' show rupees;
import 'cart_view_model.dart';
import 'sales_history_view_model.dart';
import 'receipt.dart';

class SalesView extends StatefulWidget {
  final CartViewModel cart;
  const SalesView({super.key, required this.cart});
  @override
  State<SalesView> createState() => _SalesViewState();
}

class _SalesViewState extends State<SalesView> {
  late final SalesHistoryViewModel history;
  CartViewModel get cart => widget.cart;
  int? lastReceipt;
  @override
  void initState() {
    super.initState();
    history = SalesHistoryViewModel(cart.sales)..load();
    lastReceipt = cart.receipt?.id;
    cart.addListener(changed);
  }

  void changed() {
    if (cart.receipt?.id != lastReceipt) {
      lastReceipt = cart.receipt?.id;
      history.load(offset: 0);
    }
  }

  @override
  void dispose() {
    cart.removeListener(changed);
    history.dispose();
    super.dispose();
  }

  Future<void> dates() async {
    final today = DateTime.now().toUtc().add(indiaOffset);
    final range = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2000),
      lastDate: DateTime(today.year, today.month, today.day),
      helpText: 'India dates · up to 90 days',
    );
    if (!mounted || range == null) return;
    if (storeMidnightUtc(
          range.end,
        ).difference(storeMidnightUtc(range.start)).inDays >=
        90) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Select up to 90 days.')));
      return;
    }
    await history.dates(range.start, range.end);
  }

  Widget panel(Widget child) => Container(
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: Design.border),
      borderRadius: Design.radius,
    ),
    padding: const EdgeInsets.all(Design.lg),
    child: child,
  );
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final checkout = ListenableBuilder(
        listenable: cart,
        builder: (context, _) => Column(
          spacing: Design.lg,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            panel(_Cart(cart)),
            if (cart.rows.isEmpty && cart.receipt != null)
              panel(Receipt(cart.receipt!)),
          ],
        ),
      );
      final sales = panel(
        ListenableBuilder(
          listenable: history,
          builder: (context, _) {
            final page = history.page;
            const size = SalesHistoryViewModel.size;
            String day(DateTime d) => d.toIso8601String().substring(0, 10);
            return Column(
              spacing: Design.md,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        'Sales history',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ),
                    IconButton(
                      tooltip: 'Refresh sales',
                      onPressed: () => history.load(offset: 0),
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                Align(
                  alignment: Alignment.centerLeft,
                  child: history.start == null
                      ? OutlinedButton.icon(
                          onPressed: dates,
                          icon: const Icon(Icons.date_range),
                          label: const Text('All dates'),
                        )
                      : InputChip(
                          label: Text(
                            '${day(history.start!)} – ${day(history.end!)}',
                          ),
                          onPressed: dates,
                          onDeleted: () => history.dates(null, null),
                        ),
                ),
                if (history.error case final message?)
                  ErrorState(message, retry: history.load)
                else if (page == null)
                  const LoadingState()
                else if (page.items.isEmpty)
                  const Text('No sales found for these dates.')
                else
                  for (final sale in page.items)
                    Semantics(
                      button: true,
                      label: 'Open receipt #${sale.id}',
                      child: InkWell(
                        onTap: () => showDialog<void>(
                          context: context,
                          builder: (_) => ReceiptDialog(cart.sales, sale.id),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(
                            vertical: Design.sm,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Receipt #${sale.id}',
                                      style: Theme.of(
                                        context,
                                      ).textTheme.titleMedium,
                                    ),
                                  ),
                                  Flexible(
                                    child: Text('₹${rupees(sale.totalMinor)}'),
                                  ),
                                  const Icon(Icons.chevron_right),
                                ],
                              ),
                              Text(
                                saleTime(sale.soldAt),
                                style: const TextStyle(color: Design.muted),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                if (history.offset > 0 || page?.hasMore == true)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text('Page ${history.offset ~/ size + 1}'),
                      IconButton(
                        tooltip: 'Previous sales',
                        onPressed: history.offset == 0
                            ? null
                            : () => history.load(offset: history.offset - size),
                        icon: const Icon(Icons.chevron_left),
                      ),
                      IconButton(
                        tooltip: 'Next sales',
                        onPressed: page?.hasMore == true
                            ? () => history.load(offset: history.offset + size)
                            : null,
                        icon: const Icon(Icons.chevron_right),
                      ),
                    ],
                  ),
              ],
            );
          },
        ),
      );
      if (box.maxWidth < 800) {
        return Column(
          spacing: Design.lg,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [checkout, sales],
        );
      }
      return Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(flex: 3, child: checkout),
          const SizedBox(width: Design.xl),
          Expanded(flex: 2, child: sales),
        ],
      );
    },
  );
}

class _Cart extends StatelessWidget {
  final CartViewModel cart;
  const _Cart(this.cart);
  Future<void> select(BuildContext context) async {
    final p = await pickProduct(context, cart.products, sale: true);
    if (context.mounted && p != null) cart.add(p);
  }

  Future<void> edit(BuildContext context, CartRow r) async {
    final key = GlobalKey<FormState>();
    var value = r.quantity.toString();
    final n = await showDialog<int>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit quantity'),
        content: Form(
          key: key,
          child: TextFormField(
            autofocus: true,
            keyboardType: TextInputType.number,
            initialValue: value,
            decoration: const InputDecoration(labelText: 'Units'),
            validator: (v) => cart.quantityError(v ?? ''),
            onChanged: (s) => value = s,
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              if (key.currentState!.validate()) {
                Navigator.pop(context, int.parse(value));
              }
            },
            child: const Text('Update'),
          ),
        ],
      ),
    );
    if (context.mounted && n != null) cart.quantity(r.id, n);
  }

  Future<void> review(BuildContext context) async {
    final retry = cart.uncertain;
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        scrollable: true,
        title: Text(retry ? 'Retry original sale?' : 'Confirm sale?'),
        content: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: Design.md,
          children: [
            for (final r in cart.rows)
              Text('${r.name} · ${r.sku}\n${r.quantity} × ₹${rupees(r.price)}'),
            Text(
              'Estimate ₹${rupees(cart.total)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            Text(
              retry
                  ? 'The same request will be sent. If it was already recorded, the original receipt will be returned.'
                  : 'This will deduct stock. The server verifies availability and prices.',
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(retry ? 'Retry unchanged' : 'Confirm sale'),
          ),
        ],
      ),
    );
    if (context.mounted && ok == true) await cart.confirm();
  }

  @override
  Widget build(BuildContext context) => Column(
    spacing: Design.md,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          Expanded(
            child: Text(
              'New sale',
              style: Theme.of(context).textTheme.titleLarge,
            ),
          ),
          if (!cart.locked && cart.rows.isNotEmpty)
            IconButton(
              tooltip: 'Refresh availability',
              onPressed: cart.refresh,
              icon: const Icon(Icons.refresh),
            ),
        ],
      ),
      if (!cart.locked)
        OutlinedButton.icon(
          onPressed: () => select(context),
          icon: const Icon(Icons.add),
          label: const Text('Add product'),
        ),
      if (cart.rows.isEmpty && !cart.busy)
        const Text(
          'Select a product to start a cart.',
          style: TextStyle(color: Design.muted),
        ),
      for (final r in cart.rows) ...[
        const Divider(),
        Row(
          children: [
            Expanded(
              child: Text(
                r.name,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (!cart.locked)
              IconButton(
                tooltip: 'Remove ${r.sku}',
                onPressed: () => cart.remove(r.id),
                icon: const Icon(Icons.delete_outline),
              ),
          ],
        ),
        Text(
          '${r.sku} · ₹${rupees(r.price)} each${r.stock == null ? "" : " · ${r.stock} available"}',
        ),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: Design.sm,
          children: [
            if (cart.locked)
              Text('${r.quantity} units')
            else
              OutlinedButton.icon(
                onPressed: () => edit(context, r),
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: Text('Qty ${r.quantity}'),
              ),
            Text(
              '₹${rupees(r.quantity * r.price)}',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ],
        ),
      ],
      if (cart.rows.isNotEmpty) ...[
        const Divider(),
        Text(
          'Estimate ₹${rupees(cart.total)}',
          style: Theme.of(context).textTheme.titleLarge,
        ),
        const Text(
          'Final price and stock are verified by the server.',
          style: TextStyle(color: Design.muted),
        ),
      ],
      if (cart.message case final msg?) ErrorState(msg),
      if (cart.busy)
        const LoadingState()
      else if (cart.uncertain) ...[
        const Text(
          'Unconfirmed sale. Review the original cart before retrying.',
        ),
        FilledButton(
          onPressed: () => review(context),
          child: const Text('Review pending sale'),
        ),
      ] else if (!cart.locked && cart.rows.isNotEmpty) ...[
        if (cart.validation case final invalid?) ErrorState(invalid),
        FilledButton(
          onPressed: cart.validation == null ? () => review(context) : null,
          child: const Text('Review sale'),
        ),
      ],
    ],
  );
}
