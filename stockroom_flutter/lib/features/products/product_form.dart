// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../../core/design.dart';
import '../../core/states.dart';
import 'product_form_view_model.dart';
import 'product_repository.dart';

class ProductForm extends StatefulWidget {
  final ProductRepository repository;
  final ProductDetails? product;
  const ProductForm({super.key, required this.repository, this.product});
  @override
  State<ProductForm> createState() => _ProductFormState();
}

class _ProductFormState extends State<ProductForm> {
  late final model = ProductFormViewModel(widget.repository, widget.product);
  final form = GlobalKey<FormState>();
  late final draft = widget.product == null
      ? ProductInput(
          sku: '',
          name: '',
          sellingPriceMinor: 0,
          unitCostMinor: 0,
          reorderThreshold: 0,
        )
      : ProductInput(
          sku: widget.product!.sku,
          name: widget.product!.name,
          description: widget.product!.description,
          category: widget.product!.category,
          sellingPriceMinor: widget.product!.sellingPriceMinor,
          unitCostMinor: widget.product!.unitCostMinor!,
          reorderThreshold: widget.product!.reorderThreshold,
        );

  @override
  void dispose() {
    model.dispose();
    super.dispose();
  }

  Future<void> submit() async {
    if (model.busy || !form.currentState!.validate()) return;
    form.currentState!.save();
    final saved = await model.submit(draft);
    if (mounted && saved) Navigator.pop(context, true);
  }

  Widget price(String label, int value, ValueChanged<int> save) =>
      TextFormField(
        initialValue: widget.product == null ? '' : rupees(value),
        decoration: InputDecoration(
          labelText: label,
          prefixText: '₹ ',
          errorMaxLines: 2,
        ),
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        validator: (v) => parsePaise(v!) == null
            ? 'Use ₹0–10,00,000 with up to two decimals.'
            : null,
        onSaved: (v) => save(parsePaise(v!)!),
      );

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) => PopScope(
      canPop: !model.busy,
      child: Dialog(
        insetPadding: const EdgeInsets.all(Design.lg),
        shape: RoundedRectangleBorder(borderRadius: Design.radius),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(Design.xl),
            child: AbsorbPointer(
              absorbing: model.busy,
              child: Form(
                key: form,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: Design.lg,
                  children: [
                    Text(
                      widget.product == null ? 'New product' : 'Edit product',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    TextFormField(
                      initialValue: draft.name,
                      autofocus: true,
                      decoration: const InputDecoration(
                        labelText: 'Product name',
                      ),
                      validator: (v) =>
                          v!.trim().isEmpty || v.trim().length > 120
                          ? 'Enter 1–120 characters.'
                          : null,
                      onSaved: (v) => draft.name = v!.trim(),
                    ),
                    TextFormField(
                      initialValue: draft.sku,
                      textCapitalization: TextCapitalization.characters,
                      decoration: const InputDecoration(
                        labelText: 'SKU',
                        errorMaxLines: 2,
                      ),
                      validator: (v) =>
                          RegExp(r'^[a-zA-Z0-9_.-]{1,40}$').hasMatch(v!.trim())
                          ? null
                          : 'Use 1–40 letters, digits, dots, hyphens or underscores.',
                      onSaved: (v) => draft.sku = v!.trim().toUpperCase(),
                    ),
                    DropdownButtonFormField<ProductCategory?>(
                      initialValue: draft.category,
                      decoration: const InputDecoration(labelText: 'Category'),
                      hint: const Text('Uncategorized'),
                      items: [
                        const DropdownMenuItem(
                          value: null,
                          child: Text('Uncategorized'),
                        ),
                        for (final c in ProductCategory.values)
                          DropdownMenuItem(value: c, child: Text(c.label)),
                      ],
                      onChanged: (v) => draft.category = v,
                    ),
                    price(
                      'Unit cost',
                      draft.unitCostMinor,
                      (v) => draft.unitCostMinor = v,
                    ),
                    price(
                      'Selling price',
                      draft.sellingPriceMinor,
                      (v) => draft.sellingPriceMinor = v,
                    ),
                    TextFormField(
                      initialValue: draft.reorderThreshold.toString(),
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Reorder threshold',
                      ),
                      validator: (v) =>
                          RegExp(r'^\d{1,7}$').hasMatch(v!) &&
                              int.parse(v) <= 1000000
                          ? null
                          : 'Enter 0–1,000,000 whole units.',
                      onSaved: (v) => draft.reorderThreshold = int.parse(v!),
                    ),
                    TextFormField(
                      initialValue: draft.description,
                      maxLines: 2,
                      maxLength: 500,
                      decoration: const InputDecoration(
                        labelText: 'Description (optional)',
                      ),
                      onSaved: (v) => draft.description = v,
                    ),
                    if (model.error case final error?) ErrorState(error),
                    if (model.busy)
                      const LoadingState()
                    else
                      Wrap(
                        alignment: WrapAlignment.end,
                        spacing: Design.sm,
                        children: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Cancel'),
                          ),
                          FilledButton(
                            onPressed: submit,
                            child: Text(
                              widget.product == null
                                  ? 'Create product'
                                  : 'Save changes',
                            ),
                          ),
                        ],
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
