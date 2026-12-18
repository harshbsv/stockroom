// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../../core/design.dart';
import '../sales/receipt.dart';
import 'dashboard_view_model.dart';
import 'dashboard_repository.dart';

class SummaryPanel extends StatelessWidget {
  final String title;
  final Widget child;
  const SummaryPanel(this.title, this.child, {super.key});
  @override
  Widget build(BuildContext context) => Material(
    color: Colors.white,
    shape: RoundedRectangleBorder(
      borderRadius: Design.radius,
      side: const BorderSide(color: Design.border),
    ),
    child: Padding(
      padding: const EdgeInsets.all(Design.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(title, style: Theme.of(context).textTheme.titleLarge),
          ),
          const SizedBox(height: Design.lg),
          child,
        ],
      ),
    ),
  );
}

class MetricCard extends StatelessWidget {
  final String label, value;
  final IconData icon;
  final bool alert;
  const MetricCard(
    this.label,
    this.value,
    this.icon, {
    super.key,
    this.alert = false,
  });
  @override
  Widget build(BuildContext context) => Semantics(
    container: true,
    label: '$label, $value',
    excludeSemantics: true,
    child: Container(
      padding: const EdgeInsets.all(Design.lg),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: Design.radius,
        border: Border.all(color: Design.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: Design.sm,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: alert ? Design.warning : Design.teal),
              const SizedBox(width: Design.sm),
              Expanded(
                child: Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Design.muted,
                  ),
                ),
              ),
            ],
          ),
          Text(
            value,
            style: value.length > 12
                ? Theme.of(context).textTheme.titleLarge
                : Theme.of(context).textTheme.headlineMedium,
          ),
        ],
      ),
    ),
  );
}

class MetricGrid extends StatelessWidget {
  final OverviewData data;
  const MetricGrid(this.data, {super.key});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final money = data.finances;
      final cards = [
        if (money != null)
          MetricCard(
            "Today's revenue",
            formatPaise(money.revenue),
            Icons.currency_rupee,
          ),
        MetricCard(
          "Today's sales",
          data.sales.toString(),
          Icons.receipt_long_outlined,
        ),
        if (money != null)
          MetricCard(
            'Current inventory value',
            formatPaise(money.inventory),
            Icons.inventory_2_outlined,
          ),
        MetricCard(
          'Low stock now',
          data.lowCount.toString(),
          Icons.warning_amber_rounded,
          alert: data.lowCount > 0,
        ),
      ];
      // Give long figures space before allowing the digits to wrap.
      final large = cards.any((card) => card.value.length > 12);
      final minimum = large ? 320.0 : 155.0;
      final scale = MediaQuery.textScalerOf(context).scale(14) / 14;
      final available = box.maxWidth / scale;
      final count = available >= 880 && money != null && !large
          ? 4
          : available >= minimum * 2
          ? 2
          : 1;
      return Column(
        spacing: Design.md,
        children: [
          for (var i = 0; i < cards.length; i += count)
            IntrinsicHeight(
              child: Row(
                spacing: Design.md,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (final card in cards.skip(i).take(count))
                    Expanded(child: card),
                ],
              ),
            ),
        ],
      );
    },
  );
}

class SummaryRow extends StatelessWidget {
  final String title, description, value;
  final VoidCallback onTap;
  final Color color;
  const SummaryRow({
    super.key,
    required this.title,
    required this.description,
    required this.value,
    required this.onTap,
    this.color = Design.ink,
  });
  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    focusColor: Design.mint,
    borderRadius: Design.control,
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: Design.md),
      child: Row(
        children: [
          Expanded(
            flex: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: Theme.of(context).textTheme.titleMedium),
                Text(
                  description,
                  style: Theme.of(
                    context,
                  ).textTheme.bodySmall?.copyWith(color: Design.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: Design.sm),
          Expanded(
            flex: 2,
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: TextStyle(fontWeight: FontWeight.w600, color: color),
            ),
          ),
          const Icon(Icons.chevron_right, size: 20, color: Design.muted),
        ],
      ),
    ),
  );
}

class ActivityPanel extends StatelessWidget {
  final List<SaleSummary> sales;
  final ValueChanged<int> open;
  const ActivityPanel(this.sales, this.open, {super.key});
  @override
  Widget build(BuildContext context) => SummaryPanel(
    'Recent sales',
    sales.isEmpty
        ? const Text('No sales recorded yet.')
        : Column(
            children: [
              for (final (i, s) in sales.indexed) ...[
                if (i > 0) const Divider(height: 1),
                SummaryRow(
                  title: 'Receipt #${s.id}',
                  description: saleTime(s.soldAt),
                  value: formatPaise(BigInt.from(s.totalMinor)),
                  onTap: () => open(s.id),
                ),
              ],
            ],
          ),
  );
}

class AlertsPanel extends StatelessWidget {
  final List<LowStockProduct> items;
  final ValueChanged<String> open;
  const AlertsPanel(this.items, this.open, {super.key});
  @override
  Widget build(BuildContext context) => SummaryPanel(
    'Low-stock alerts',
    items.isEmpty
        ? const Text('No products at or below their reorder threshold.')
        : Column(
            children: [
              for (final (i, p) in items.indexed) ...[
                if (i > 0) const Divider(height: 1),
                SummaryRow(
                  title: p.name,
                  description: '${p.sku} · Reorder at ${p.reorderThreshold}',
                  value: p.onHand == 0 ? 'Out of stock' : '${p.onHand} left',
                  color: p.onHand == 0 ? Design.error : Design.warning,
                  onTap: () => open(p.sku),
                ),
              ],
            ],
          ),
  );
}
