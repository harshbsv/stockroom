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
import '../sales/sale_summary.dart' as _it6959k4;

abstract class SalePage
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SalePage._({
    required this.items,
    required this.hasMore,
  });

  factory SalePage({
    required List<_it6959k4.SaleSummary> items,
    required bool hasMore,
  }) = _SalePageImpl;

  factory SalePage.fromJson(Map<String, dynamic> jsonSerialization) {
    return SalePage(
      items: _iypq7r88.Protocol().deserialize<List<_it6959k4.SaleSummary>>(
        jsonSerialization['items'],
      ),
      hasMore: _isc.BoolJsonExtension.fromJson(jsonSerialization['hasMore']),
    );
  }

  List<_it6959k4.SaleSummary> items;

  bool hasMore;

  /// Returns a shallow copy of this [SalePage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SalePage copyWith({
    List<_it6959k4.SaleSummary>? items,
    bool? hasMore,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SalePage',
      'items': items.toJson(valueToJson: (v) => v.toJson()),
      'hasMore': hasMore,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SalePage',
      'items': items.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'hasMore': hasMore,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _SalePageImpl extends SalePage {
  _SalePageImpl({
    required List<_it6959k4.SaleSummary> items,
    required bool hasMore,
  }) : super._(
         items: items,
         hasMore: hasMore,
       );

  /// Returns a shallow copy of this [SalePage]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SalePage copyWith({
    List<_it6959k4.SaleSummary>? items,
    bool? hasMore,
  }) {
    return SalePage(
      items: items ?? this.items.map((e0) => e0.copyWith()).toList(),
      hasMore: hasMore ?? this.hasMore,
    );
  }
}
