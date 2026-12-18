import 'package:stockroom_client/stockroom_client.dart';
import '../inventory/pending_store.dart';
export 'package:stockroom_client/stockroom_client.dart'
    show
        SaleCommand,
        CartLineInput,
        SaleDetails,
        SalePage,
        SaleQuery,
        SaleSummary;

class SalesFailure implements Exception {
  final String message;
  final bool unknown, denied;
  const SalesFailure(this.message, {this.unknown = false, this.denied = false});
}

class SalesRepository {
  final EndpointSale _api;
  final PendingStore _store;
  SalesRepository(this._api, this._store);

  String _key(int member) => 'stockroom.sale.v1.${_store.api}.$member';
  String? pending(int member) => _store.read(_key(member));
  void save(int member, String payload) {
    final old = pending(member);
    if (old != null && old != payload) throw StateError('Pending sale');
    _store.write(_key(member), payload);
  }

  void clear(int member, String payload) {
    if (pending(member) == payload) _store.remove(_key(member));
  }

  Future<T> _call<T>(Future<T> Function() call, {bool write = false}) async {
    try {
      return await call();
    } on SaleError catch (e) {
      throw SalesFailure(e.message);
    } on AccessDenied {
      throw const SalesFailure('Workspace access denied.', denied: true);
    } on ServerpodClientUnauthorized {
      throw const SalesFailure('Session expired. Sign in again.', denied: true);
    } catch (_) {
      throw SalesFailure(
        write
            ? 'Sale outcome unknown. Retry the original request to reconcile it.'
            : 'Unable to load sales. Check your connection.',
        unknown: write,
      );
    }
  }

  Future<SaleDetails> create(SaleCommand command) =>
      _call(() => _api.create(command), write: true);
  Future<SaleDetails> get(int id) => _call(() => _api.get(id));
  Future<SalePage> list(SaleQuery q) => _call(() => _api.list(q));
}
