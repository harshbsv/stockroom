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
import '../catalog/product_category.dart' as _idrgc2jk;

abstract class ProductInput
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ProductInput._({
    required this.sku,
    required this.name,
    this.description,
    this.category,
    required this.unitCostMinor,
    required this.sellingPriceMinor,
    required this.reorderThreshold,
  });

  factory ProductInput({
    required String sku,
    required String name,
    String? description,
    _idrgc2jk.ProductCategory? category,
    required int unitCostMinor,
    required int sellingPriceMinor,
    required int reorderThreshold,
  }) = _ProductInputImpl;

  factory ProductInput.fromJson(Map<String, dynamic> jsonSerialization) {
    return ProductInput(
      sku: jsonSerialization['sku'] as String,
      name: jsonSerialization['name'] as String,
      description: jsonSerialization['description'] as String?,
      category: jsonSerialization['category'] == null
          ? null
          : _idrgc2jk.ProductCategory.fromJson(
              (jsonSerialization['category'] as String),
            ),
      unitCostMinor: jsonSerialization['unitCostMinor'] as int,
      sellingPriceMinor: jsonSerialization['sellingPriceMinor'] as int,
      reorderThreshold: jsonSerialization['reorderThreshold'] as int,
    );
  }

  String sku;

  String name;

  String? description;

  _idrgc2jk.ProductCategory? category;

  int unitCostMinor;

  int sellingPriceMinor;

  int reorderThreshold;

  /// Returns a shallow copy of this [ProductInput]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ProductInput copyWith({
    String? sku,
    String? name,
    String? description,
    _idrgc2jk.ProductCategory? category,
    int? unitCostMinor,
    int? sellingPriceMinor,
    int? reorderThreshold,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ProductInput',
      'sku': sku,
      'name': name,
      if (description != null) 'description': description,
      if (category != null) 'category': category?.toJson(),
      'unitCostMinor': unitCostMinor,
      'sellingPriceMinor': sellingPriceMinor,
      'reorderThreshold': reorderThreshold,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ProductInput',
      'sku': sku,
      'name': name,
      if (description != null) 'description': description,
      if (category != null) 'category': category?.toJson(),
      'unitCostMinor': unitCostMinor,
      'sellingPriceMinor': sellingPriceMinor,
      'reorderThreshold': reorderThreshold,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ProductInputImpl extends ProductInput {
  _ProductInputImpl({
    required String sku,
    required String name,
    String? description,
    _idrgc2jk.ProductCategory? category,
    required int unitCostMinor,
    required int sellingPriceMinor,
    required int reorderThreshold,
  }) : super._(
         sku: sku,
         name: name,
         description: description,
         category: category,
         unitCostMinor: unitCostMinor,
         sellingPriceMinor: sellingPriceMinor,
         reorderThreshold: reorderThreshold,
       );

  /// Returns a shallow copy of this [ProductInput]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ProductInput copyWith({
    String? sku,
    String? name,
    Object? description = _Undefined,
    Object? category = _Undefined,
    int? unitCostMinor,
    int? sellingPriceMinor,
    int? reorderThreshold,
  }) {
    return ProductInput(
      sku: sku ?? this.sku,
      name: name ?? this.name,
      description: description is String? ? description : this.description,
      category: category is _idrgc2jk.ProductCategory?
          ? category
          : this.category,
      unitCostMinor: unitCostMinor ?? this.unitCostMinor,
      sellingPriceMinor: sellingPriceMinor ?? this.sellingPriceMinor,
      reorderThreshold: reorderThreshold ?? this.reorderThreshold,
    );
  }
}
