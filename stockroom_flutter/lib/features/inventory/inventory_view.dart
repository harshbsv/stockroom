// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../../core/design.dart';
import '../../core/states.dart';
import '../products/product_repository.dart';
import 'inventory_history_view_model.dart';
import 'inventory_repository.dart';
import 'pending_store.dart';
import 'product_picker.dart';
import 'stock_form.dart';
import 'stock_form_view_model.dart';

class InventoryView extends StatefulWidget {
  final InventoryRepository inventory;
  final ProductRepository products;
  final int member;
  const InventoryView({
    super.key,
    required this.inventory,
    required this.products,
    required this.member,
  });
  @override
  State<InventoryView> createState() => _InventoryViewState();
}

class _InventoryViewState extends State<InventoryView> {
  late final InventoryHistoryViewModel history;
  StockIntent? pending;
  bool storageError = false;
  @override
  void initState() {
    super.initState();
    history = InventoryHistoryViewModel(widget.inventory, widget.products)
      ..load();
    readPending();
  }

  void readPending() {
    try {
      pending = widget.inventory.store.pending(widget.member);
      storageError = false;
    } catch (_) {
      storageError = true;
    }
  }

  @override
  void dispose() {
    history.dispose();
    super.dispose();
  }

  Future<void> open(bool receipt) async {
    final model = receipt
        ? StockReceiptViewModel(
            widget.inventory,
            widget.products,
            widget.member,
            pending: pending,
          )
        : StockAdjustmentViewModel(
            widget.inventory,
            widget.products,
            widget.member,
            pending: pending,
          );
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => StockForm(model: model),
    );
    if (!mounted) return;
    setState(readPending);
    if (model.result != null || pending != null) await history.load(offset: 0);
  }

  Future<void> filter() async {
    final p = await pickProduct(context, widget.products, history: true);
    if (mounted && p != null) await history.selectProduct(p);
  }

  Future<void> dates() async {
    final today = DateTime.now().toUtc().add(indiaOffset);
    final range = await showDateRangePicker(
      context: context,
      helpText: 'Select dates in India (up to 90 days)',
      firstDate: DateTime(2000),
      lastDate: DateTime(today.year, today.month, today.day),
      initialDateRange: history.start == null
          ? null
          : DateTimeRange(start: history.start!, end: history.end!),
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

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: history,
    builder: (context, _) {
      final rows = history.rows;
      const size = InventoryHistoryViewModel.pageSize;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Design.lg,
        children: [
          if (storageError)
            ErrorState(
              'Recovery storage unavailable. Check browser storage before sending stock changes.',
              retry: () => setState(readPending),
            )
          else if (pending != null) ...[
            const ErrorState(
              'Unconfirmed stock change. Review it before recording another movement.',
            ),
            OutlinedButton(
              onPressed: () => open(pending!.receipt),
              child: const Text('Review request'),
            ),
          ] else
            Wrap(
              spacing: Design.sm,
              runSpacing: Design.sm,
              children: [
                FilledButton.icon(
                  onPressed: () => open(true),
                  icon: const Icon(Icons.add),
                  label: const Text('Receive stock'),
                ),
                OutlinedButton.icon(
                  onPressed: () => open(false),
                  icon: const Icon(Icons.tune),
                  label: const Text('Adjust stock'),
                ),
              ],
            ),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Movement history',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: 'Refresh history',
                onPressed: () => history.load(offset: 0),
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          Wrap(
            spacing: Design.sm,
            runSpacing: Design.sm,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              if (history.product case final p?)
                InputChip(
                  label: Text('${p.name} · ${p.sku}'),
                  onPressed: filter,
                  onDeleted: () => history.selectProduct(null),
                )
              else
                OutlinedButton.icon(
                  onPressed: filter,
                  icon: const Icon(Icons.inventory_2_outlined),
                  label: const Text('All products'),
                ),
              if (history.start case final start?)
                InputChip(
                  label: Text('${_date(start)} – ${_date(history.end!)}'),
                  onPressed: dates,
                  onDeleted: () => history.dates(null, null),
                )
              else
                OutlinedButton.icon(
                  onPressed: dates,
                  icon: const Icon(Icons.date_range),
                  label: const Text('All dates'),
                ),
            ],
          ),
          if (history.error case final error?)
            ErrorState(error, retry: history.load)
          else if (rows == null)
            const LoadingState()
          else if (rows.isEmpty)
            const EmptyState(
              icon: Icons.swap_vert,
              title: 'No movements found',
              description: 'Check the filters or record a stock change.',
            )
          else
            _Movements(rows),
          if (history.offset > 0 || history.hasMore)
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                Text('Page ${history.offset ~/ size + 1}'),
                IconButton(
                  tooltip: 'Previous page',
                  onPressed: history.offset == 0
                      ? null
                      : () => history.load(offset: history.offset - size),
                  icon: const Icon(Icons.chevron_left),
                ),
                IconButton(
                  tooltip: 'Next page',
                  onPressed: history.hasMore
                      ? () => history.load(offset: history.offset + size)
                      : null,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
        ],
      );
    },
  );
}

String _date(DateTime d) => d.toIso8601String().substring(0, 10);

class _Movements extends StatelessWidget {
  final List<MovementRow> rows;
  const _Movements(this.rows);
  static const widths = [4, 2, 2, 3, 4, 3];
  Widget line(List<Widget> cells) => Row(
    children: [
      for (final (i, w) in cells.indexed)
        Expanded(
          flex: widths[i],
          child: Padding(
            padding: const EdgeInsets.only(right: Design.sm),
            child: w,
          ),
        ),
    ],
  );
  Widget entry(MovementRow row, bool wide) {
    final m = row.movement;
    final date = m.createdAt.toUtc().add(indiaOffset).toIso8601String();
    final time = '${date.substring(0, 10)}  ${date.substring(11, 16)} IST';
    final product = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          row.product.name,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        Text(row.product.sku, style: const TextStyle(color: Design.muted)),
      ],
    );
    final type = Text(switch (m.type) {
      MovementType.receipt => 'Receipt',
      MovementType.adjustment => 'Adjustment',
      MovementType.sale => 'Sale',
    });
    final positive = m.quantityDelta > 0;
    final delta = Text(
      '${positive ? "+" : ""}${m.quantityDelta}',
      style: TextStyle(
        color: positive ? Design.success : Design.warning,
        fontWeight: FontWeight.bold,
      ),
    );
    final balance = '${m.quantityBefore} to ${m.quantityAfter}';
    return Padding(
      padding: const EdgeInsets.all(Design.lg),
      child: wide
          ? line([
              product,
              type,
              delta,
              Text(balance),
              Text(m.reason ?? '—'),
              Text(time),
            ])
          : Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Design.sm,
              children: [
                Row(
                  children: [
                    Expanded(child: product),
                    delta,
                  ],
                ),
                Wrap(
                  spacing: Design.md,
                  children: [type, Text('$balance units')],
                ),
                if (m.reason != null) Text(m.reason!),
                Text(time, style: const TextStyle(color: Design.muted)),
              ],
            ),
    );
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final wide = box.maxWidth >= 840;
      final decoration = BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Design.border),
        borderRadius: Design.radius,
      );
      if (!wide) {
        return Column(
          spacing: Design.md,
          children: [
            for (final r in rows)
              Container(decoration: decoration, child: entry(r, false)),
          ],
        );
      }
      return Container(
        decoration: decoration,
        child: Table(
          children: [
            TableRow(
              children: [
                Padding(
                  padding: const EdgeInsets.all(Design.lg),
                  child: DefaultTextStyle(
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      color: Design.muted,
                    ),
                    child: line([
                      for (final label in [
                        'Product',
                        'Type',
                        'Change',
                        'Before to After',
                        'Reason',
                        'Date',
                      ])
                        Text(label),
                    ]),
                  ),
                ),
              ],
            ),
            for (final r in rows)
              TableRow(
                decoration: const BoxDecoration(
                  border: Border(top: BorderSide(color: Design.border)),
                ),
                children: [entry(r, true)],
              ),
          ],
        ),
      );
    },
  );
}
