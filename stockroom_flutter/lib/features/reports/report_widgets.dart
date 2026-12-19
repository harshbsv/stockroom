// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../../core/design.dart';
import '../dashboard/dashboard_view_model.dart' show formatPaise;
import '../dashboard/dashboard_widgets.dart' show MetricCard;
import '../sales/receipt.dart';
import 'reports_repository.dart';
import 'sales_report_view_model.dart';

class ReportDateFilter extends StatelessWidget {
  final DateTime start, end, today;
  final ValueChanged<int>? preset;
  final void Function(DateTime, DateTime)? select;
  const ReportDateFilter({
    super.key,
    required this.start,
    required this.end,
    required this.today,
    this.preset,
    this.select,
  });

  Future<void> _custom(BuildContext context) async {
    final dates = await showDateRangePicker(
      context: context,
      firstDate: DateTime(1970),
      lastDate: DateTime(9999, 12, 31),
      currentDate: today,
      initialDateRange: DateTimeRange(start: start, end: end),
      helpText: 'Select up to 90 days',
      saveText: 'Apply',
    );
    if (context.mounted && dates != null) select?.call(dates.start, dates.end);
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    spacing: Design.sm,
    children: [
      Wrap(
        spacing: Design.sm,
        runSpacing: Design.sm,
        children: [
          for (final days in [1, 7])
            ChoiceChip(
              label: Text(days == 1 ? 'Today' : 'Last 7 days'),
              selected:
                  end == today && end.difference(start).inDays == days - 1,
              onSelected: preset == null ? null : (_) => preset!(days),
            ),
          OutlinedButton.icon(
            onPressed: select == null ? null : () => _custom(context),
            icon: const Icon(Icons.date_range_outlined),
            label: const Text('Custom dates'),
          ),
        ],
      ),
      Text(
        '${businessDate(start)} – ${businessDate(end)} · IST',
        style: const TextStyle(color: Design.muted),
      ),
    ],
  );
}

class ReportSummary extends StatelessWidget {
  final SalesReportPage data;
  const ReportSummary(this.data, {super.key});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final cards = [
        MetricCard(
          'Revenue',
          formatPaise(BigInt.parse(data.revenueMinor)),
          Icons.currency_rupee,
        ),
        MetricCard(
          'Completed sales',
          data.saleCount.toString(),
          Icons.receipt_long_outlined,
        ),
        MetricCard(
          'Average sale',
          formatPaise(BigInt.parse(data.averageMinor)),
          Icons.functions,
        ),
      ];
      final available =
          box.maxWidth * 14 / MediaQuery.textScalerOf(context).scale(14);
      if (available < (cards.any((c) => c.value.length > 12) ? 1000 : 630)) {
        return Column(
          spacing: Design.md,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: cards,
        );
      }
      return Row(
        spacing: Design.md,
        children: [for (final card in cards) Expanded(child: card)],
      );
    },
  );
}

class ReportRows extends StatelessWidget {
  final List<SaleSummary> items;
  final ValueChanged<int> open;
  const ReportRows(this.items, this.open, {super.key});
  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      String amount(SaleSummary row) =>
          formatPaise(BigInt.from(row.totalMinor));
      final wide =
          box.maxWidth >= MediaQuery.textScalerOf(context).scale(14) * 45;
      if (!wide) {
        return Column(
          children: [
            for (final row in items)
              Card(
                child: InkWell(
                  onTap: () => open(row.id),
                  child: Padding(
                    padding: const EdgeInsets.all(Design.md),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: Design.xs,
                      children: [
                        Text(
                          'Receipt #${row.id}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        Text(saleTime(row.soldAt)),
                        Text('Lines: ${row.lineCount}'),
                        Text(
                          amount(row),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      }
      return Table(
        columnWidths: const {
          0: FlexColumnWidth(1.1),
          1: FlexColumnWidth(2),
          2: FlexColumnWidth(.7),
          3: FlexColumnWidth(1.4),
        },
        defaultVerticalAlignment: TableCellVerticalAlignment.middle,
        border: const TableBorder(
          horizontalInside: BorderSide(color: Design.border),
        ),
        children: [
          TableRow(
            children: [
              for (final title in [
                'Receipt',
                'Transaction time',
                'Lines',
                'Total',
              ])
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: Design.md),
                  child: Text(
                    title,
                    textAlign: title == 'Total'
                        ? TextAlign.right
                        : TextAlign.left,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
            ],
          ),
          for (final row in items)
            TableRow(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton(
                    onPressed: () => open(row.id),
                    child: Text('#${row.id}'),
                  ),
                ),
                Text(saleTime(row.soldAt)),
                Text('${row.lineCount}'),
                Text(
                  amount(row),
                  textAlign: TextAlign.right,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
        ],
      );
    },
  );
}
