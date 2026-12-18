/* AUTOMATICALLY GENERATED CODE DO NOT MODIFY */
/*   To generate run: "serverpod generate"    */

// ignore_for_file: implementation_imports
// ignore_for_file: library_private_types_in_public_api
// ignore_for_file: non_constant_identifier_names
// ignore_for_file: public_member_api_docs
// ignore_for_file: type_literal_in_constant_pattern
// ignore_for_file: use_super_parameters
// ignore_for_file: invalid_use_of_internal_member

// ignore_for_file: no_leading_underscores_for_library_prefixes
import 'package:serverpod_client/serverpod_client.dart' as _isc;

abstract class CartLineInput
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  CartLineInput._({
    required this.productId,
    required this.quantity,
    required this.expectedUnitPriceMinor,
  });

  factory CartLineInput({
    required int productId,
    required int quantity,
    required int expectedUnitPriceMinor,
  }) = _CartLineInputImpl;

  factory CartLineInput.fromJson(Map<String, dynamic> jsonSerialization) {
    return CartLineInput(
      productId: jsonSerialization['productId'] as int,
      quantity: jsonSerialization['quantity'] as int,
      expectedUnitPriceMinor:
          jsonSerialization['expectedUnitPriceMinor'] as int,
    );
  }

  int productId;

  int quantity;

  int expectedUnitPriceMinor;

  /// Returns a shallow copy of this [CartLineInput]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  CartLineInput copyWith({
    int? productId,
    int? quantity,
    int? expectedUnitPriceMinor,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'CartLineInput',
      'productId': productId,
      'quantity': quantity,
      'expectedUnitPriceMinor': expectedUnitPriceMinor,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'CartLineInput',
      'productId': productId,
      'quantity': quantity,
      'expectedUnitPriceMinor': expectedUnitPriceMinor,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _CartLineInputImpl extends CartLineInput {
  _CartLineInputImpl({
    required int productId,
    required int quantity,
    required int expectedUnitPriceMinor,
  }) : super._(
         productId: productId,
         quantity: quantity,
         expectedUnitPriceMinor: expectedUnitPriceMinor,
       );

  /// Returns a shallow copy of this [CartLineInput]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  CartLineInput copyWith({
    int? productId,
    int? quantity,
    int? expectedUnitPriceMinor,
  }) {
    return CartLineInput(
      productId: productId ?? this.productId,
      quantity: quantity ?? this.quantity,
      expectedUnitPriceMinor:
          expectedUnitPriceMinor ?? this.expectedUnitPriceMinor,
    );
  }
}
