import 'package:stockroom/features/inventory/pending_store.dart';
import 'package:stockroom/features/sales/sales_repository.dart';
import 'package:stockroom_client/stockroom_client.dart';

SalesRepository fakeSales([FakeSale? api]) =>
    SalesRepository(api ?? FakeSale(), PendingStore('test'));

class FakeSale implements EndpointSale {
  final calls = <SaleCommand>[];
  Future<SaleDetails> Function(SaleCommand)? submit;
  Future<SalePage> Function(SaleQuery)? readPage;
  bool unavailable = false;
  SaleQuery? query;
  SaleDetails receipt = SaleDetails(
    id: 12,
    soldAt: DateTime.utc(2026, 12, 18),
    currencyCode: 'INR',
    totalMinor: 19999,
    lineCount: 1,
    lines: [
      SaleLineDetails(
        productId: 1,
        productNameSnapshot: 'Original tote',
        skuSnapshot: 'OLD',
        quantity: 1,
        unitPriceMinor: 19999,
        lineTotalMinor: 19999,
      ),
    ],
  );
  @override
  Future<SalePage> list(SaleQuery q) async {
    query = q;
    if (readPage != null) return readPage!(q);
    return SalePage(items: [], hasMore: false);
  }

  @override
  Future<SaleDetails> get(int id) async {
    if (unavailable) {
      throw SaleError(code: 'notFound', message: 'Sale not found.');
    }
    return receipt;
  }

  @override
  Future<SaleDetails> create(SaleCommand command) async {
    calls.add(command);
    return submit == null ? receipt : await submit!(command);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
