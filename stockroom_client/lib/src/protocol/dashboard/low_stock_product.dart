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

abstract class LowStockProduct
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  LowStockProduct._({
    required this.id,
    required this.name,
    required this.sku,
    required this.onHand,
    required this.reorderThreshold,
  });

  factory LowStockProduct({
    required int id,
    required String name,
    required String sku,
    required int onHand,
    required int reorderThreshold,
  }) = _LowStockProductImpl;

  factory LowStockProduct.fromJson(Map<String, dynamic> jsonSerialization) {
    return LowStockProduct(
      id: jsonSerialization['id'] as int,
      name: jsonSerialization['name'] as String,
      sku: jsonSerialization['sku'] as String,
      onHand: jsonSerialization['onHand'] as int,
      reorderThreshold: jsonSerialization['reorderThreshold'] as int,
    );
  }

  int id;

  String name;

  String sku;

  int onHand;

  int reorderThreshold;

  /// Returns a shallow copy of this [LowStockProduct]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  LowStockProduct copyWith({
    int? id,
    String? name,
    String? sku,
    int? onHand,
    int? reorderThreshold,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'LowStockProduct',
      'id': id,
      'name': name,
      'sku': sku,
      'onHand': onHand,
      'reorderThreshold': reorderThreshold,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'LowStockProduct',
      'id': id,
      'name': name,
      'sku': sku,
      'onHand': onHand,
      'reorderThreshold': reorderThreshold,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _LowStockProductImpl extends LowStockProduct {
  _LowStockProductImpl({
    required int id,
    required String name,
    required String sku,
    required int onHand,
    required int reorderThreshold,
  }) : super._(
         id: id,
         name: name,
         sku: sku,
         onHand: onHand,
         reorderThreshold: reorderThreshold,
       );

  /// Returns a shallow copy of this [LowStockProduct]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  LowStockProduct copyWith({
    int? id,
    String? name,
    String? sku,
    int? onHand,
    int? reorderThreshold,
  }) {
    return LowStockProduct(
      id: id ?? this.id,
      name: name ?? this.name,
      sku: sku ?? this.sku,
      onHand: onHand ?? this.onHand,
      reorderThreshold: reorderThreshold ?? this.reorderThreshold,
    );
  }
}
