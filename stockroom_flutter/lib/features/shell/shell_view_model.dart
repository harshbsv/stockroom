import 'package:flutter/foundation.dart';
import '../session/auth_repository.dart';

enum Destination {
  overview,
  products,
  inventory,
  sales,
  reports,
  settings;

  String get label => name[0].toUpperCase() + name.substring(1);
  String get path => '/$name';
  bool get managerOnly => this == inventory || this == reports;
}

class ShellViewModel extends ChangeNotifier {
  final Member member;
  ShellViewModel(this.member);
  late final destinations = List<Destination>.unmodifiable(
    Destination.values.where((d) => !d.managerOnly || member.role == 'manager'),
  );
  Destination _current = Destination.overview;
  Destination get current => _current;
  String _productQuery = '';
  String get productQuery => _productQuery;
  void openProduct(String sku) {
    _productQuery = sku;
    open(Destination.products.path);
  }

  void open(String path) {
    final next =
        destinations.where((d) => d.path == path).firstOrNull ??
        Destination.overview;
    if (next == _current) return;
    if (next != Destination.products) _productQuery = '';
    _current = next;
    notifyListeners();
  }
}
