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

abstract class ProductDetails
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  ProductDetails._({
    required this.id,
    required this.sku,
    required this.name,
    this.description,
    this.category,
    this.unitCostMinor,
    required this.sellingPriceMinor,
    required this.reorderThreshold,
    required this.onHand,
    required this.isActive,
  });

  factory ProductDetails({
    required int id,
    required String sku,
    required String name,
    String? description,
    _idrgc2jk.ProductCategory? category,
    int? unitCostMinor,
    required int sellingPriceMinor,
    required int reorderThreshold,
    required int onHand,
    required bool isActive,
  }) = _ProductDetailsImpl;

  factory ProductDetails.fromJson(Map<String, dynamic> jsonSerialization) {
    return ProductDetails(
      id: jsonSerialization['id'] as int,
      sku: jsonSerialization['sku'] as String,
      name: jsonSerialization['name'] as String,
      description: jsonSerialization['description'] as String?,
      category: jsonSerialization['category'] == null
          ? null
          : _idrgc2jk.ProductCategory.fromJson(
              (jsonSerialization['category'] as String),
            ),
      unitCostMinor: jsonSerialization['unitCostMinor'] as int?,
      sellingPriceMinor: jsonSerialization['sellingPriceMinor'] as int,
      reorderThreshold: jsonSerialization['reorderThreshold'] as int,
      onHand: jsonSerialization['onHand'] as int,
      isActive: _isc.BoolJsonExtension.fromJson(jsonSerialization['isActive']),
    );
  }

  int id;

  String sku;

  String name;

  String? description;

  _idrgc2jk.ProductCategory? category;

  int? unitCostMinor;

  int sellingPriceMinor;

  int reorderThreshold;

  int onHand;

  bool isActive;

  /// Returns a shallow copy of this [ProductDetails]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  ProductDetails copyWith({
    int? id,
    String? sku,
    String? name,
    String? description,
    _idrgc2jk.ProductCategory? category,
    int? unitCostMinor,
    int? sellingPriceMinor,
    int? reorderThreshold,
    int? onHand,
    bool? isActive,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'ProductDetails',
      'id': id,
      'sku': sku,
      'name': name,
      if (description != null) 'description': description,
      if (category != null) 'category': category?.toJson(),
      if (unitCostMinor != null) 'unitCostMinor': unitCostMinor,
      'sellingPriceMinor': sellingPriceMinor,
      'reorderThreshold': reorderThreshold,
      'onHand': onHand,
      'isActive': isActive,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'ProductDetails',
      'id': id,
      'sku': sku,
      'name': name,
      if (description != null) 'description': description,
      if (category != null) 'category': category?.toJson(),
      if (unitCostMinor != null) 'unitCostMinor': unitCostMinor,
      'sellingPriceMinor': sellingPriceMinor,
      'reorderThreshold': reorderThreshold,
      'onHand': onHand,
      'isActive': isActive,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _ProductDetailsImpl extends ProductDetails {
  _ProductDetailsImpl({
    required int id,
    required String sku,
    required String name,
    String? description,
    _idrgc2jk.ProductCategory? category,
    int? unitCostMinor,
    required int sellingPriceMinor,
    required int reorderThreshold,
    required int onHand,
    required bool isActive,
  }) : super._(
         id: id,
         sku: sku,
         name: name,
         description: description,
         category: category,
         unitCostMinor: unitCostMinor,
         sellingPriceMinor: sellingPriceMinor,
         reorderThreshold: reorderThreshold,
         onHand: onHand,
         isActive: isActive,
       );

  /// Returns a shallow copy of this [ProductDetails]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  ProductDetails copyWith({
    int? id,
    String? sku,
    String? name,
    Object? description = _Undefined,
    Object? category = _Undefined,
    Object? unitCostMinor = _Undefined,
    int? sellingPriceMinor,
    int? reorderThreshold,
    int? onHand,
    bool? isActive,
  }) {
    return ProductDetails(
      id: id ?? this.id,
      sku: sku ?? this.sku,
      name: name ?? this.name,
      description: description is String? ? description : this.description,
      category: category is _idrgc2jk.ProductCategory?
          ? category
          : this.category,
      unitCostMinor: unitCostMinor is int? ? unitCostMinor : this.unitCostMinor,
      sellingPriceMinor: sellingPriceMinor ?? this.sellingPriceMinor,
      reorderThreshold: reorderThreshold ?? this.reorderThreshold,
      onHand: onHand ?? this.onHand,
      isActive: isActive ?? this.isActive,
    );
  }
}
