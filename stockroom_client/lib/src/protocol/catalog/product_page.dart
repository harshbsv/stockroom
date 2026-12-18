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
import 'package:stockroom_client/src/protocol/protocol.dart' as _iypq7r88;
import '../catalog/product_details.dart' as _icjlipx7;

abstract class ProductPage
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ProductPage._({
    required this.items,
    required this.total,
  });

  factory ProductPage({
    required List<_icjlipx7.ProductDetails> items,
    required int total,
  }) = _ProductPageImpl;

  factory ProductPage.fromJson(Map<String, dynamic> jsonSerialization) {
    return ProductPage(
      items: _iypq7r88.Protocol().deserialize<List<_icjlipx7.ProductDetails>>(
        jsonSerialization['items'],
      ),
      total: jsonSerialization['total'] as int,
    );
  }

  List<_icjlipx7.ProductDetails> items;

  int total;

  /// Returns a shallow copy of this [ProductPage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ProductPage copyWith({
    List<_icjlipx7.ProductDetails>? items,
    int? total,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ProductPage',
      'items': items.toJson(valueToJson: (v) => v.toJson()),
      'total': total,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ProductPage',
      'items': items.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'total': total,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _ProductPageImpl extends ProductPage {
  _ProductPageImpl({
    required List<_icjlipx7.ProductDetails> items,
    required int total,
  }) : super._(
         items: items,
         total: total,
       );

  /// Returns a shallow copy of this [ProductPage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ProductPage copyWith({
    List<_icjlipx7.ProductDetails>? items,
    int? total,
  }) {
    return ProductPage(
      items: items ?? this.items.map((e0) => e0.copyWith()).toList(),
      total: total ?? this.total,
    );
  }
}
