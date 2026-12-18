// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../../core/design.dart';
import '../../core/states.dart';
import '../sales/receipt.dart';
import '../sales/sales_repository.dart';
import 'dashboard_repository.dart';
import 'dashboard_view_model.dart';
import 'dashboard_widgets.dart';
import 'revenue_chart.dart';

class DashboardView extends StatefulWidget {
  final DashboardRepository repository;
  final SalesRepository sales;
  final bool manager;
  final ValueChanged<String> openProduct;
  const DashboardView({
    super.key,
    required this.repository,
    required this.sales,
    required this.manager,
    required this.openProduct,
  });
  @override
  State<DashboardView> createState() => _DashboardViewState();
}

class _DashboardViewState extends State<DashboardView> {
  late final DashboardViewModel model;
  @override
  void initState() {
    super.initState();
    model = DashboardViewModel(widget.repository, manager: widget.manager)
      ..refresh();
  }

  @override
  void dispose() {
    model.dispose();
    super.dispose();
  }

  void receipt(int id) => showDialog<void>(
    context: context,
    builder: (_) => ReceiptDialog(widget.sales, id),
  );

  Widget content(OverviewData data) => LayoutBuilder(
    builder: (context, box) {
      final money = data.finances;
      final recent = ActivityPanel(data.recent, receipt);
      final alerts = AlertsPanel(data.low, widget.openProduct);
      final chart = money == null
          ? null
          : SummaryPanel('Revenue · Last 7 days', RevenueChart(money.trend));
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Design.lg,
        children: [
          MetricGrid(data),
          if (box.maxWidth >= 790)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: Design.lg,
              children: [
                Expanded(
                  flex: money == null ? 2 : 3,
                  child: Column(
                    spacing: Design.lg,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [?chart, recent],
                  ),
                ),
                Expanded(flex: 2, child: alerts),
              ],
            )
          else ...[
            ?chart,
            recent,
            alerts,
          ],
        ],
      );
    },
  );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) {
      final data = model.data;
      final type = Theme.of(context).textTheme;
      return Column(
        spacing: Design.lg,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text(
                    'Overview',
                    style: MediaQuery.sizeOf(context).width < Design.tablet
                        ? type.headlineMedium
                        : type.headlineLarge,
                  ),
                ),
              ),
              IconButton.outlined(
                tooltip: 'Refresh overview',
                onPressed: model.loading ? null : model.refresh,
                icon: const Icon(Icons.refresh),
              ),
            ],
          ),
          if (data != null)
            Text(
              '${businessLabel(data.date, year: true)} · Updated ${saleTime(data.refreshedAt).substring(11)}',
              style: const TextStyle(color: Design.muted),
            ),
          if (model.loading && data != null)
            const LinearProgressIndicator(
              semanticsLabel: 'Refreshing overview',
            ),
          if (model.error case final error?)
            ErrorState(error, retry: model.refresh)
          else if (data != null)
            content(data)
          else
            const LoadingState(),
        ],
      );
    },
  );
}
