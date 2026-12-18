// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../../core/design.dart';
import '../products/product_form_view_model.dart' show rupees;
import '../../core/states.dart';
import '../products/product_list_view_model.dart';
import '../products/product_repository.dart';

Future<ProductDetails?> pickProduct(
  BuildContext context,
  ProductRepository products, {
  bool history = false,
  bool sale = false,
}) => showDialog<ProductDetails>(
  context: context,
  builder: (_) => _Picker(products, history, sale),
);

class _Picker extends StatefulWidget {
  final ProductRepository products;
  final bool history, sale;
  const _Picker(this.products, this.history, this.sale);
  @override
  State<_Picker> createState() => _PickerState();
}

class _PickerState extends State<_Picker> {
  late final ProductListViewModel model;
  @override
  void initState() {
    super.initState();
    model = ProductListViewModel(widget.products)..load();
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
      width: 480,
      height: 560,
      padding: const EdgeInsets.all(Design.lg),
      child: ListenableBuilder(
        listenable: model,
        builder: (context, _) {
          final page = model.page;
          return Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Select product',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                  ),
                  const CloseButton(),
                ],
              ),
              TextField(
                onChanged: model.search,
                decoration: const InputDecoration(
                  labelText: 'Search name or SKU',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              if (widget.history)
                CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Archived products'),
                  value: model.status == ProductStatus.archived,
                  onChanged: (v) => model.filter(
                    v == true ? ProductStatus.archived : ProductStatus.active,
                    null,
                  ),
                ),
              Expanded(
                child: model.error != null
                    ? Center(child: ErrorState(model.error!, retry: model.load))
                    : page == null
                    ? const LoadingState()
                    : page.items.isEmpty
                    ? const Center(child: Text('No products found.'))
                    : ListView(
                        children: [
                          for (final p in page.items)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(p.name),
                              subtitle: Text(
                                widget.sale
                                    ? '${p.sku} · ₹${rupees(p.sellingPriceMinor)}'
                                    : p.sku,
                              ),
                              enabled: !widget.sale || p.onHand > 0,
                              trailing: Text('${p.onHand} units'),
                              onTap: () => Navigator.pop(context, p),
                            ),
                        ],
                      ),
              ),
              if (page != null && page.total > ProductListViewModel.pageSize)
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${model.offset + 1}–${model.offset + page.items.length} of ${page.total}',
                      ),
                    ),
                    IconButton(
                      tooltip: 'Previous products',
                      onPressed: model.offset == 0
                          ? null
                          : () => model.load(
                              offset:
                                  model.offset - ProductListViewModel.pageSize,
                            ),
                      icon: const Icon(Icons.chevron_left),
                    ),
                    IconButton(
                      tooltip: 'Next products',
                      onPressed: model.offset + page.items.length >= page.total
                          ? null
                          : () => model.load(
                              offset:
                                  model.offset + ProductListViewModel.pageSize,
                            ),
                      icon: const Icon(Icons.chevron_right),
                    ),
                  ],
                ),
            ],
          );
        },
      ),
    ),
  );
}
