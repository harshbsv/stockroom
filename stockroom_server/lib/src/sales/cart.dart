import 'dart:convert';
import 'package:serverpod/serverpod.dart';
import '../generated/protocol.dart';

const maxExactId = 9007199254740991;
const maxSaleProducts = 50;
const maxSaleQuantity = 100000;
const maxSaleUnitPrice = 100000000;
const maxSaleTotal = 1000000000000;

Never invalidSale(String message) =>
    throw SaleError(code: 'validationFailed', message: message);

typedef CartItem = ({int quantity, int price});

/// A versioned, immutable representation of the caller's intent, independent
/// of line order and of how many times an item appeared in the cart.
class Cart {
  final UuidValue key;
  final Map<int, CartItem> items;
  final String fingerprint;
  Cart._(this.key, this.items, this.fingerprint);
  static final _uuid = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-[1-8][0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
    caseSensitive: false,
  );

  factory Cart(SaleCommand command, int actor) {
    if (!_uuid.hasMatch(command.requestId) || command.lines.isEmpty) {
      invalidSale('Provide a request UUID and at least one product.');
    }
    final merged = <int, CartItem>{};
    for (final line in command.lines) {
      final id = line.productId;
      final price = line.expectedUnitPriceMinor;
      final prior = merged[id];
      final quantity = prior?.quantity ?? 0;
      if (id < 1 ||
          id > maxExactId ||
          price < 0 ||
          price > maxSaleUnitPrice ||
          line.quantity < 1 ||
          line.quantity > maxSaleQuantity - quantity) {
        invalidSale(
          'Invalid product, price or quantity. Use up to 100,000 units per product.',
        );
      }
      if (prior != null && prior.price != price) {
        invalidSale('Conflicting prices for one product.');
      }
      merged[id] = (quantity: quantity + line.quantity, price: price);
      if (merged.length > maxSaleProducts) {
        invalidSale('Use at most 50 distinct products.');
      }
    }
    final ids = merged.keys.toList()..sort();
    final canonical = jsonEncode([
      1,
      actor,
      for (final id in ids) [id, merged[id]!.quantity, merged[id]!.price],
    ]);
    return Cart._(
      UuidValue.fromString(command.requestId),
      Map.unmodifiable(merged),
      canonical,
    );
  }
}
