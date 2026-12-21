// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../../core/design.dart';
import '../../core/states.dart';
import 'product_picker.dart';
import 'stock_form_view_model.dart';

class StockForm extends StatefulWidget {
  final StockFormViewModel model;
  const StockForm({super.key, required this.model});
  @override
  State<StockForm> createState() => _StockFormState();
}

class _StockFormState extends State<StockForm> {
  StockFormViewModel get model => widget.model;
  @override
  void dispose() {
    model.dispose();
    super.dispose();
  }

  Future<void> choose() async {
    final p = await pickProduct(context, model.products);
    if (mounted && p != null) model.edit(product: p);
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) {
      final p = model.product;
      final pending = model.intent;
      final confirmed = model.state == StockState.confirmed;
      final title = model.receipt ? 'Receive stock' : 'Adjust stock';
      return PopScope(
        canPop: !model.sending,
        child: Dialog(
          insetPadding: const EdgeInsets.all(Design.lg),
          shape: RoundedRectangleBorder(borderRadius: Design.radius),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 460),
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(Design.xl),
              child: Column(
                spacing: Design.lg,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    confirmed ? 'Movement confirmed' : title,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  if (confirmed) ...[
                    Text(
                      'Movement #${model.result!.id}  ·  ${model.result!.quantityBefore} to ${model.result!.quantityAfter} units',
                    ),
                    if (p != null)
                      Text(
                        '${p.name} · ${p.sku}\nCurrent stock: ${p.onHand} units',
                      ),
                  ] else if (pending != null) ...[
                    Text(pending.label),
                    Text(
                      'Change: ${pending.delta > 0 ? "+" : ""}${pending.delta} units\nReason: ${pending.reason.isEmpty ? "—" : pending.reason}',
                    ),
                    if (!model.sending) ...[
                      const Text(
                        'Outcome unknown. A retry sends the original request unchanged. Check history before starting another operation.',
                      ),
                      SelectableText('Request ${pending.requestId}'),
                    ],
                  ] else ...[
                    OutlinedButton.icon(
                      onPressed: choose,
                      icon: const Icon(Icons.inventory_2_outlined),
                      label: Text(
                        p == null ? 'Select product' : '${p.name} · ${p.sku}',
                      ),
                    ),
                    if (p != null) Text('Reported stock: ${p.onHand} units'),
                    TextFormField(
                      initialValue: model.amount,
                      key: const ValueKey('units'),
                      keyboardType: TextInputType.numberWithOptions(
                        signed: !model.receipt,
                      ),
                      onChanged: (v) => model.edit(amount: v),
                      decoration: InputDecoration(
                        labelText: model.receipt ? 'Quantity' : 'Signed change',
                        hintText: model.receipt ? 'e.g. 5' : 'e.g. +5 or -2',
                      ),
                    ),
                    TextFormField(
                      initialValue: model.reason,
                      key: const ValueKey('reason'),
                      maxLength: 500,
                      maxLines: 2,
                      onChanged: (v) => model.edit(reason: v),
                      decoration: InputDecoration(
                        labelText: model.receipt
                            ? 'Reason (optional)'
                            : 'Reason',
                      ),
                    ),
                    if (model.preview case final after?)
                      Container(
                        padding: const EdgeInsets.all(Design.md),
                        decoration: BoxDecoration(
                          color: Design.canvas,
                          borderRadius: Design.control,
                        ),
                        child: Text(
                          'Preview: ${p!.onHand} to $after units',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    const Text(
                      'The server checks the latest stock before applying this change.',
                    ),
                  ],
                  if (model.message case final message?) ErrorState(message),
                  if (model.sending)
                    const LoadingState()
                  else
                    Wrap(
                      alignment: WrapAlignment.end,
                      spacing: Design.sm,
                      runSpacing: Design.sm,
                      children: [
                        if (!confirmed)
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: Text(pending == null ? 'Cancel' : 'Close'),
                          ),
                        FilledButton(
                          onPressed: confirmed
                              ? () => Navigator.pop(context)
                              : model.submit,
                          child: Text(
                            confirmed
                                ? 'Done'
                                : pending != null
                                ? 'Retry original request'
                                : title,
                          ),
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ),
        ),
      );
    },
  );
}
