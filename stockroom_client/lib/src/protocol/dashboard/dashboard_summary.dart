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
import '../dashboard/dashboard_finances.dart' as _ikpalk4j;
import '../dashboard/low_stock_product.dart' as _istoopk6;
import '../sales/sale_summary.dart' as _it6959k4;

abstract class DashboardSummary
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  DashboardSummary._({
    required this.businessDate,
    required this.todaySaleCount,
    required this.lowStockCount,
    required this.lowStockProducts,
    required this.recentSales,
    this.finances,
  });

  factory DashboardSummary({
    required String businessDate,
    required int todaySaleCount,
    required int lowStockCount,
    required List<_istoopk6.LowStockProduct> lowStockProducts,
    required List<_it6959k4.SaleSummary> recentSales,
    _ikpalk4j.DashboardFinances? finances,
  }) = _DashboardSummaryImpl;

  factory DashboardSummary.fromJson(Map<String, dynamic> jsonSerialization) {
    return DashboardSummary(
      businessDate: jsonSerialization['businessDate'] as String,
      todaySaleCount: jsonSerialization['todaySaleCount'] as int,
      lowStockCount: jsonSerialization['lowStockCount'] as int,
      lowStockProducts: _iypq7r88.Protocol()
          .deserialize<List<_istoopk6.LowStockProduct>>(
            jsonSerialization['lowStockProducts'],
          ),
      recentSales: _iypq7r88.Protocol()
          .deserialize<List<_it6959k4.SaleSummary>>(
            jsonSerialization['recentSales'],
          ),
      finances: jsonSerialization['finances'] == null
          ? null
          : _iypq7r88.Protocol().deserialize<_ikpalk4j.DashboardFinances>(
              jsonSerialization['finances'],
            ),
    );
  }

  String businessDate;

  int todaySaleCount;

  int lowStockCount;

  List<_istoopk6.LowStockProduct> lowStockProducts;

  List<_it6959k4.SaleSummary> recentSales;

  _ikpalk4j.DashboardFinances? finances;

  /// Returns a shallow copy of this [DashboardSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  DashboardSummary copyWith({
    String? businessDate,
    int? todaySaleCount,
    int? lowStockCount,
    List<_istoopk6.LowStockProduct>? lowStockProducts,
    List<_it6959k4.SaleSummary>? recentSales,
    _ikpalk4j.DashboardFinances? finances =
        const _UndefinedDashboardSummary$finances(),
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DashboardSummary',
      'businessDate': businessDate,
      'todaySaleCount': todaySaleCount,
      'lowStockCount': lowStockCount,
      'lowStockProducts': lowStockProducts.toJson(
        valueToJson: (v) => v.toJson(),
      ),
      'recentSales': recentSales.toJson(valueToJson: (v) => v.toJson()),
      if (finances != null) 'finances': finances?.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DashboardSummary',
      'businessDate': businessDate,
      'todaySaleCount': todaySaleCount,
      'lowStockCount': lowStockCount,
      'lowStockProducts': lowStockProducts.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      'recentSales': recentSales.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
      if (finances != null) 'finances': finances?.toJsonForProtocol(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _UndefinedDashboardSummary$finances extends _isc.UndefinedSentinel
    implements _ikpalk4j.DashboardFinances {
  const _UndefinedDashboardSummary$finances();
}

class _DashboardSummaryImpl extends DashboardSummary {
  _DashboardSummaryImpl({
    required String businessDate,
    required int todaySaleCount,
    required int lowStockCount,
    required List<_istoopk6.LowStockProduct> lowStockProducts,
    required List<_it6959k4.SaleSummary> recentSales,
    _ikpalk4j.DashboardFinances? finances,
  }) : super._(
         businessDate: businessDate,
         todaySaleCount: todaySaleCount,
         lowStockCount: lowStockCount,
         lowStockProducts: lowStockProducts,
         recentSales: recentSales,
         finances: finances,
       );

  /// Returns a shallow copy of this [DashboardSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  DashboardSummary copyWith({
    String? businessDate,
    int? todaySaleCount,
    int? lowStockCount,
    List<_istoopk6.LowStockProduct>? lowStockProducts,
    List<_it6959k4.SaleSummary>? recentSales,
    _ikpalk4j.DashboardFinances? finances =
        const _UndefinedDashboardSummary$finances(),
  }) {
    return DashboardSummary(
      businessDate: businessDate ?? this.businessDate,
      todaySaleCount: todaySaleCount ?? this.todaySaleCount,
      lowStockCount: lowStockCount ?? this.lowStockCount,
      lowStockProducts:
          lowStockProducts ??
          this.lowStockProducts.map((e0) => e0.copyWith()).toList(),
      recentSales:
          recentSales ?? this.recentSales.map((e0) => e0.copyWith()).toList(),
      finances: finances is _isc.UndefinedSentinel
          ? this.finances?.copyWith()
          : finances,
    );
  }
}
