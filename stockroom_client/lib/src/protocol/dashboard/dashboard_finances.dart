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
import '../dashboard/daily_revenue.dart' as _i9ayy0n8;

/// Exact integer paise encoded in base 10 for web clients.
abstract class DashboardFinances
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  DashboardFinances._({
    required this.todayRevenueMinor,
    required this.inventoryValueMinor,
    required this.revenueTrend,
  });

  factory DashboardFinances({
    required String todayRevenueMinor,
    required String inventoryValueMinor,
    required List<_i9ayy0n8.DailyRevenue> revenueTrend,
  }) = _DashboardFinancesImpl;

  factory DashboardFinances.fromJson(Map<String, dynamic> jsonSerialization) {
    return DashboardFinances(
      todayRevenueMinor: jsonSerialization['todayRevenueMinor'] as String,
      inventoryValueMinor: jsonSerialization['inventoryValueMinor'] as String,
      revenueTrend: _iypq7r88.Protocol()
          .deserialize<List<_i9ayy0n8.DailyRevenue>>(
            jsonSerialization['revenueTrend'],
          ),
    );
  }

  String todayRevenueMinor;

  String inventoryValueMinor;

  List<_i9ayy0n8.DailyRevenue> revenueTrend;

  /// Returns a shallow copy of this [DashboardFinances]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  DashboardFinances copyWith({
    String? todayRevenueMinor,
    String? inventoryValueMinor,
    List<_i9ayy0n8.DailyRevenue>? revenueTrend,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DashboardFinances',
      'todayRevenueMinor': todayRevenueMinor,
      'inventoryValueMinor': inventoryValueMinor,
      'revenueTrend': revenueTrend.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DashboardFinances',
      'todayRevenueMinor': todayRevenueMinor,
      'inventoryValueMinor': inventoryValueMinor,
      'revenueTrend': revenueTrend.toJson(
        valueToJson: (v) => v.toJsonForProtocol(),
      ),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _DashboardFinancesImpl extends DashboardFinances {
  _DashboardFinancesImpl({
    required String todayRevenueMinor,
    required String inventoryValueMinor,
    required List<_i9ayy0n8.DailyRevenue> revenueTrend,
  }) : super._(
         todayRevenueMinor: todayRevenueMinor,
         inventoryValueMinor: inventoryValueMinor,
         revenueTrend: revenueTrend,
       );

  /// Returns a shallow copy of this [DashboardFinances]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  DashboardFinances copyWith({
    String? todayRevenueMinor,
    String? inventoryValueMinor,
    List<_i9ayy0n8.DailyRevenue>? revenueTrend,
  }) {
    return DashboardFinances(
      todayRevenueMinor: todayRevenueMinor ?? this.todayRevenueMinor,
      inventoryValueMinor: inventoryValueMinor ?? this.inventoryValueMinor,
      revenueTrend:
          revenueTrend ?? this.revenueTrend.map((e0) => e0.copyWith()).toList(),
    );
  }
}
