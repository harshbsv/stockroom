// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../../core/design.dart';
import '../../core/states.dart';
import '../dashboard/dashboard_widgets.dart' show SummaryPanel;
import '../sales/receipt.dart';
import '../sales/sales_repository.dart';
import 'download.dart' if (dart.library.js_interop) 'browser_download.dart';
import 'reports_repository.dart';
import 'report_widgets.dart';
import 'sales_report_view_model.dart';

class SalesReportView extends StatefulWidget {
  final ReportsRepository repository;
  final SalesRepository sales;
  const SalesReportView({
    super.key,
    required this.repository,
    required this.sales,
  });
  @override
  State<SalesReportView> createState() => _ReportState();
}

class _ReportState extends State<SalesReportView> {
  late final SalesReportViewModel model;
  @override
  void initState() {
    super.initState();
    model = SalesReportViewModel(widget.repository, downloadCsv)..load();
  }

  @override
  void dispose() {
    model.dispose();
    super.dispose();
  }

  void open(int id) => showDialog<void>(
    context: context,
    builder: (_) => ReceiptDialog(widget.sales, id),
  );

  Widget transactions(SalesReportPage page) {
    const size = ReportsRepository.pageSize;
    final from = model.offset;
    final to = from + page.items.length;
    return SummaryPanel(
      'Transactions',
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Design.md,
        children: [
          ReportRows(page.items, open),
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('${from + 1}–$to of ${page.saleCount}'),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Previous page',
                    onPressed: from == 0 || model.exporting
                        ? null
                        : () => model.load(from - size),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  IconButton(
                    tooltip: 'Next page',
                    onPressed: to >= page.saleCount || model.exporting
                        ? null
                        : () => model.load(to),
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) {
      final page = model.data;
      final busy = model.exporting;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: Design.lg,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            runSpacing: Design.md,
            spacing: Design.md,
            children: [
              ReportDateFilter(
                start: model.start,
                end: model.end,
                today: model.today,
                preset: busy ? null : model.preset,
                select: busy ? null : model.select,
              ),
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.center,
                spacing: Design.sm,
                children: [
                  IconButton(
                    tooltip: 'Refresh report',
                    onPressed: busy || model.loading
                        ? null
                        : () => model.load(),
                    icon: const Icon(Icons.refresh),
                  ),
                  FilledButton.icon(
                    onPressed: busy || page == null || page.saleCount == 0
                        ? null
                        : model.export,
                    icon: busy
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.download_outlined),
                    label: Text(busy ? 'Exporting…' : 'Export CSV'),
                  ),
                ],
              ),
            ],
          ),
          if (model.validation case final message?) ErrorState(message),
          if (model.exportError case final message?)
            ErrorState(message, retry: busy ? null : model.export),
          if (model.loading) const LoadingState(),
          if (model.error case final message?)
            ErrorState(message, retry: () => model.load(model.offset)),
          if (page != null) ...[
            ReportSummary(page),
            if (page.items.isEmpty)
              const EmptyState(
                icon: Icons.receipt_long_outlined,
                title: 'No completed sales',
                description: 'Choose another date range to see transactions.',
              )
            else
              transactions(page),
          ],
        ],
      );
    },
  );
}
