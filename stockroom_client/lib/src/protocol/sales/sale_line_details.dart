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

abstract class SaleLineDetails
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SaleLineDetails._({
    required this.productId,
    required this.skuSnapshot,
    required this.productNameSnapshot,
    required this.quantity,
    required this.unitPriceMinor,
    required this.lineTotalMinor,
  });

  factory SaleLineDetails({
    required int productId,
    required String skuSnapshot,
    required String productNameSnapshot,
    required int quantity,
    required int unitPriceMinor,
    required int lineTotalMinor,
  }) = _SaleLineDetailsImpl;

  factory SaleLineDetails.fromJson(Map<String, dynamic> jsonSerialization) {
    return SaleLineDetails(
      productId: jsonSerialization['productId'] as int,
      skuSnapshot: jsonSerialization['skuSnapshot'] as String,
      productNameSnapshot: jsonSerialization['productNameSnapshot'] as String,
      quantity: jsonSerialization['quantity'] as int,
      unitPriceMinor: jsonSerialization['unitPriceMinor'] as int,
      lineTotalMinor: jsonSerialization['lineTotalMinor'] as int,
    );
  }

  int productId;

  String skuSnapshot;

  String productNameSnapshot;

  int quantity;

  int unitPriceMinor;

  int lineTotalMinor;

  /// Returns a shallow copy of this [SaleLineDetails]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SaleLineDetails copyWith({
    int? productId,
    String? skuSnapshot,
    String? productNameSnapshot,
    int? quantity,
    int? unitPriceMinor,
    int? lineTotalMinor,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SaleLineDetails',
      'productId': productId,
      'skuSnapshot': skuSnapshot,
      'productNameSnapshot': productNameSnapshot,
      'quantity': quantity,
      'unitPriceMinor': unitPriceMinor,
      'lineTotalMinor': lineTotalMinor,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SaleLineDetails',
      'productId': productId,
      'skuSnapshot': skuSnapshot,
      'productNameSnapshot': productNameSnapshot,
      'quantity': quantity,
      'unitPriceMinor': unitPriceMinor,
      'lineTotalMinor': lineTotalMinor,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _SaleLineDetailsImpl extends SaleLineDetails {
  _SaleLineDetailsImpl({
    required int productId,
    required String skuSnapshot,
    required String productNameSnapshot,
    required int quantity,
    required int unitPriceMinor,
    required int lineTotalMinor,
  }) : super._(
         productId: productId,
         skuSnapshot: skuSnapshot,
         productNameSnapshot: productNameSnapshot,
         quantity: quantity,
         unitPriceMinor: unitPriceMinor,
         lineTotalMinor: lineTotalMinor,
       );

  /// Returns a shallow copy of this [SaleLineDetails]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SaleLineDetails copyWith({
    int? productId,
    String? skuSnapshot,
    String? productNameSnapshot,
    int? quantity,
    int? unitPriceMinor,
    int? lineTotalMinor,
  }) {
    return SaleLineDetails(
      productId: productId ?? this.productId,
      skuSnapshot: skuSnapshot ?? this.skuSnapshot,
      productNameSnapshot: productNameSnapshot ?? this.productNameSnapshot,
      quantity: quantity ?? this.quantity,
      unitPriceMinor: unitPriceMinor ?? this.unitPriceMinor,
      lineTotalMinor: lineTotalMinor ?? this.lineTotalMinor,
    );
  }
}
