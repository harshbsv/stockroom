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

abstract class DailyRevenue
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  DailyRevenue._({
    required this.businessDate,
    required this.revenueMinor,
  });

  factory DailyRevenue({
    required String businessDate,
    required String revenueMinor,
  }) = _DailyRevenueImpl;

  factory DailyRevenue.fromJson(Map<String, dynamic> jsonSerialization) {
    return DailyRevenue(
      businessDate: jsonSerialization['businessDate'] as String,
      revenueMinor: jsonSerialization['revenueMinor'] as String,
    );
  }

  String businessDate;

  String revenueMinor;

  /// Returns a shallow copy of this [DailyRevenue]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  DailyRevenue copyWith({
    String? businessDate,
    String? revenueMinor,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'DailyRevenue',
      'businessDate': businessDate,
      'revenueMinor': revenueMinor,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'DailyRevenue',
      'businessDate': businessDate,
      'revenueMinor': revenueMinor,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _DailyRevenueImpl extends DailyRevenue {
  _DailyRevenueImpl({
    required String businessDate,
    required String revenueMinor,
  }) : super._(
         businessDate: businessDate,
         revenueMinor: revenueMinor,
       );

  /// Returns a shallow copy of this [DailyRevenue]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  DailyRevenue copyWith({
    String? businessDate,
    String? revenueMinor,
  }) {
    return DailyRevenue(
      businessDate: businessDate ?? this.businessDate,
      revenueMinor: revenueMinor ?? this.revenueMinor,
    );
  }
}
