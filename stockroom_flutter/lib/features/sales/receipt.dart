// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../../core/design.dart';
import '../../core/states.dart';
import '../inventory/inventory_history_view_model.dart' show indiaOffset;
import '../products/product_form_view_model.dart' show rupees;
import 'sale_details_view_model.dart';
import 'sales_repository.dart';

String saleTime(DateTime time) =>
    '${time.toUtc().add(indiaOffset).toIso8601String().substring(0, 16).replaceAll("T", " ")} IST';

class Receipt extends StatelessWidget {
  final SaleDetails sale;
  const Receipt(this.sale, {super.key});
  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    spacing: Design.md,
    children: [
      Text(
        'Receipt #${sale.id}',
        style: Theme.of(context).textTheme.titleLarge,
      ),
      Text(saleTime(sale.soldAt)),
      const Divider(),
      for (final l in sale.lines)
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l.productNameSnapshot,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  Text(
                    '${l.skuSnapshot} · ${l.quantity} × ₹${rupees(l.unitPriceMinor)}',
                  ),
                ],
              ),
            ),
            Text('₹${rupees(l.lineTotalMinor)}'),
          ],
        ),
      const Divider(),
      Text(
        'Total  ₹${rupees(sale.totalMinor)}',
        textAlign: TextAlign.end,
        style: Theme.of(context).textTheme.titleLarge,
      ),
    ],
  );
}

class ReceiptDialog extends StatefulWidget {
  final SalesRepository sales;
  final int id;
  const ReceiptDialog(this.sales, this.id, {super.key});
  @override
  State<ReceiptDialog> createState() => _ReceiptDialogState();
}

class _ReceiptDialogState extends State<ReceiptDialog> {
  late final SaleDetailsViewModel model;
  @override
  void initState() {
    super.initState();
    model = SaleDetailsViewModel(widget.sales, widget.id)..load();
  }

  @override
  void dispose() {
    model.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Dialog(
    insetPadding: const EdgeInsets.all(Design.lg),
    child: Container(
      width: 490,
      padding: const EdgeInsets.all(Design.xl),
      child: SingleChildScrollView(
        child: Column(
          children: [
            const Align(alignment: Alignment.centerRight, child: CloseButton()),
            ListenableBuilder(
              listenable: model,
              builder: (_, _) => model.error != null
                  ? ErrorState(model.error!, retry: model.load)
                  : model.details == null
                  ? const LoadingState()
                  : Receipt(model.details!),
            ),
          ],
        ),
      ),
    ),
  );
}
