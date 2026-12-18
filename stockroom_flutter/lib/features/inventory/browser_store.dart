import 'package:web/web.dart' as web;
import 'pending_store.dart' show PendingStore;

PendingStore createPendingStore(String api) => _TabStore(api);

class _TabStore extends PendingStore {
  _TabStore(super.api);
  @override
  String? read(String key) => web.window.sessionStorage.getItem(key);
  @override
  void write(String key, String value) =>
      web.window.sessionStorage.setItem(key, value);
  @override
  void remove(String key) => web.window.sessionStorage.removeItem(key);
}
