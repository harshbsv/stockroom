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
import 'package:serverpod/serverpod.dart' as _is;
import 'package:stockroom_server/src/generated/protocol.dart' as _itwvhbqu;
import '../sales/sale_summary.dart' as _it6959k4;

abstract class SalesReportPage
    implements _is.SerializableModel, _is.ProtocolSerialization {
  SalesReportPage._({
    required this.items,
    required this.saleCount,
    required this.revenueMinor,
    required this.averageMinor,
  });

  factory SalesReportPage({
    required List<_it6959k4.SaleSummary> items,
    required int saleCount,
    required String revenueMinor,
    required String averageMinor,
  }) = _SalesReportPageImpl;

  factory SalesReportPage.fromJson(Map<String, dynamic> jsonSerialization) {
    return SalesReportPage(
      items: _itwvhbqu.Protocol().deserialize<List<_it6959k4.SaleSummary>>(
        jsonSerialization['items'],
      ),
      saleCount: jsonSerialization['saleCount'] as int,
      revenueMinor: jsonSerialization['revenueMinor'] as String,
      averageMinor: jsonSerialization['averageMinor'] as String,
    );
  }

  List<_it6959k4.SaleSummary> items;

  int saleCount;

  String revenueMinor;

  String averageMinor;

  /// Returns a shallow copy of this [SalesReportPage]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  SalesReportPage copyWith({
    List<_it6959k4.SaleSummary>? items,
    int? saleCount,
    String? revenueMinor,
    String? averageMinor,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SalesReportPage',
      'items': items.toJson(valueToJson: (v) => v.toJson()),
      'saleCount': saleCount,
      'revenueMinor': revenueMinor,
      'averageMinor': averageMinor,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SalesReportPage',
      'items': items.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'saleCount': saleCount,
      'revenueMinor': revenueMinor,
      'averageMinor': averageMinor,
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _SalesReportPageImpl extends SalesReportPage {
  _SalesReportPageImpl({
    required List<_it6959k4.SaleSummary> items,
    required int saleCount,
    required String revenueMinor,
    required String averageMinor,
  }) : super._(
         items: items,
         saleCount: saleCount,
         revenueMinor: revenueMinor,
         averageMinor: averageMinor,
       );

  /// Returns a shallow copy of this [SalesReportPage]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  SalesReportPage copyWith({
    List<_it6959k4.SaleSummary>? items,
    int? saleCount,
    String? revenueMinor,
    String? averageMinor,
  }) {
    return SalesReportPage(
      items: items ?? this.items.map((e0) => e0.copyWith()).toList(),
      saleCount: saleCount ?? this.saleCount,
      revenueMinor: revenueMinor ?? this.revenueMinor,
      averageMinor: averageMinor ?? this.averageMinor,
    );
  }
}
