// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import '../../core/design.dart';
import '../../core/states.dart';
import 'product_form.dart';
import 'product_form_view_model.dart';
import 'product_list_view_model.dart';
import 'product_repository.dart';

class ProductList extends StatefulWidget {
  final ProductRepository repository;
  final bool manager;
  final String initialQuery;
  const ProductList({
    this.initialQuery = "",
    super.key,
    required this.repository,
    required this.manager,
  });
  @override
  State<ProductList> createState() => _ProductListState();
}

class _ProductListState extends State<ProductList> {
  late final ProductListViewModel model;
  final searchText = TextEditingController();
  @override
  void initState() {
    super.initState();
    searchText.text = widget.initialQuery;
    model = ProductListViewModel(
      widget.repository,
      initialQuery: widget.initialQuery,
    )..load();
  }

  @override
  void dispose() {
    searchText.dispose();
    model.dispose();
    super.dispose();
  }

  void feedback(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> edit([ProductDetails? product]) async {
    final saved = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (_) =>
          ProductForm(repository: widget.repository, product: product),
    );
    if (!mounted || saved != true) return;
    feedback(product == null ? 'Product created.' : 'Product updated.');
    await model.load(offset: product == null ? 0 : null);
  }

  Future<void> archive(ProductDetails p) async {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Archive product?'),
        content: Text(
          '${p.name} (${p.sku}) will leave the active catalog. Its SKU will remain reserved.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Archive'),
          ),
        ],
      ),
    );
    if (!mounted || yes != true) return;
    if (await model.archive(p.id) && mounted) feedback('Product archived.');
  }

  Widget actions(ProductDetails p) => PopupMenuButton<String>(
    tooltip: 'Actions for ${p.sku}',
    enabled: !model.busy && p.unitCostMinor != null,
    onSelected: (v) => v == 'edit' ? edit(p) : archive(p),
    itemBuilder: (_) => [
      const PopupMenuItem(value: 'edit', child: Text('Edit')),
      PopupMenuItem(
        value: 'archive',
        enabled: p.onHand == 0,
        child: const Text('Archive'),
      ),
    ],
  );

  Widget filters(double width) {
    final search = TextField(
      controller: searchText,
      onChanged: model.search,
      maxLength: 120,
      decoration: const InputDecoration(
        counterText: '',
        labelText: 'Search name or SKU',
        prefixIcon: Icon(Icons.search),
      ),
    );
    final categories = DropdownButtonFormField<ProductCategory?>(
      isExpanded: true,
      initialValue: model.category,
      decoration: const InputDecoration(labelText: 'Category'),
      hint: const Text('All categories'),
      items: [
        const DropdownMenuItem(value: null, child: Text('All categories')),
        for (final c in ProductCategory.values)
          DropdownMenuItem(value: c, child: Text(c.label)),
      ],
      onChanged: (c) => model.filter(model.status, c),
    );
    final statuses = DropdownButtonFormField<ProductStatus>(
      isExpanded: true,
      initialValue: model.status,
      decoration: const InputDecoration(labelText: 'Status'),
      items: [
        for (final s in ProductStatus.values)
          DropdownMenuItem(
            value: s,
            child: Text(switch (s) {
              ProductStatus.active => 'Active',
              ProductStatus.archived => 'Archived',
              ProductStatus.lowStock => 'Low stock',
            }),
          ),
      ],
      onChanged: (s) => model.filter(s!, model.category),
    );
    final add = FilledButton.icon(
      onPressed: model.busy ? null : () => edit(),
      icon: const Icon(Icons.add),
      label: const Text('Add product'),
    );
    if (width >= 820) {
      return Row(
        spacing: Design.md,
        children: [
          Expanded(child: search),
          SizedBox(width: 180, child: categories),
          SizedBox(width: 150, child: statuses),
          if (widget.manager) add,
        ],
      );
    }
    return Column(
      spacing: Design.md,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        search,
        Row(
          spacing: Design.sm,
          children: [
            Expanded(flex: 6, child: categories),
            Expanded(flex: 5, child: statuses),
          ],
        ),
        if (widget.manager) add,
      ],
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: model,
    builder: (context, _) => LayoutBuilder(
      builder: (context, box) {
        final page = model.page;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            filters(box.maxWidth),
            const SizedBox(height: Design.xl),
            if (model.error case final message?)
              ErrorState(message, retry: model.load)
            else if (page == null)
              const Padding(
                padding: EdgeInsets.all(Design.xxl),
                child: LoadingState(),
              )
            else if (page.items.isEmpty)
              const EmptyState(
                icon: Icons.inventory_2_outlined,
                title: 'No products found',
                description: 'Try a different search or filter.',
              )
            else ...[
              if (box.maxWidth >= 800)
                _table(page.items, box.maxWidth)
              else
                for (final p in page.items) _card(p),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      '${model.offset + 1}–${model.offset + page.items.length} of ${page.total} products',
                    ),
                  ),
                  IconButton(
                    tooltip: 'Previous page',
                    onPressed: model.offset == 0
                        ? null
                        : () => model.load(
                            offset:
                                model.offset - ProductListViewModel.pageSize,
                          ),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  IconButton(
                    tooltip: 'Next page',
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
          ],
        );
      },
    ),
  );

  Widget _stock(ProductDetails p) {
    final (text, color) = !p.isActive
        ? ('Archived', Design.muted)
        : p.onHand == 0
        ? ('Out of stock', Design.error)
        : p.onHand <= p.reorderThreshold
        ? ('Low stock', Design.warning)
        : ('In stock', Design.success);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: .065),
        borderRadius: Design.control,
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _name(ProductDetails p) => Column(
    mainAxisSize: MainAxisSize.min,
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(p.name, style: Theme.of(context).textTheme.titleMedium),
      Text(p.sku, style: const TextStyle(fontSize: 12, color: Design.muted)),
    ],
  );

  Widget _table(List<ProductDetails> rows, double width) {
    final editable = widget.manager && model.status != ProductStatus.archived;
    return Material(
      color: Colors.white,
      shape: RoundedRectangleBorder(
        side: const BorderSide(color: Design.border),
        borderRadius: Design.radius,
      ),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(
            minWidth: width,
          ),
          child: DataTable(
            horizontalMargin: 16,
            columnSpacing: 16,
            dataRowMinHeight: 68,
            dataRowMaxHeight: double.infinity,
            columns: [
              const DataColumn(
                label: Text('Product'),
                columnWidth: FixedColumnWidth(180),
              ),
              const DataColumn(label: Text('Category')),
              if (widget.manager)
                const DataColumn(label: Text('Unit cost'), numeric: true),
              const DataColumn(label: Text('Price'), numeric: true),
              const DataColumn(label: Text('On hand'), numeric: true),
              const DataColumn(label: Text('Reorder at'), numeric: true),
              const DataColumn(label: Text('Status')),
              if (editable) const DataColumn(label: Text('')),
            ],
            rows: [
              for (final p in rows)
                DataRow(
                  cells: [
                    DataCell(_name(p)),
                    DataCell(Text(p.category?.label ?? '—')),
                    if (widget.manager)
                      DataCell(
                        Text(
                          p.unitCostMinor == null
                              ? '—'
                              : '₹${rupees(p.unitCostMinor!)}',
                        ),
                      ),
                    DataCell(Text('₹${rupees(p.sellingPriceMinor)}')),
                    DataCell(Text('${p.onHand}')),
                    DataCell(Text('${p.reorderThreshold}')),
                    DataCell(_stock(p)),
                    if (editable) DataCell(actions(p)),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _card(ProductDetails p) => Container(
    margin: const EdgeInsets.only(bottom: Design.md),
    padding: const EdgeInsets.all(Design.lg),
    decoration: BoxDecoration(
      color: Colors.white,
      border: Border.all(color: Design.border),
      borderRadius: Design.radius,
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: Design.sm,
      children: [
        Row(
          children: [
            Expanded(child: _name(p)),
            if (widget.manager && p.isActive) actions(p),
          ],
        ),
        if (p.category != null) Text(p.category!.label),
        Wrap(
          spacing: Design.lg,
          children: [
            Text('Price ₹${rupees(p.sellingPriceMinor)}'),
            if (widget.manager && p.unitCostMinor != null)
              Text('Unit cost ₹${rupees(p.unitCostMinor!)}'),
          ],
        ),
        Text('On hand ${p.onHand}   ·   Reorder at ${p.reorderThreshold}'),
        _stock(p),
      ],
    ),
  );
}
