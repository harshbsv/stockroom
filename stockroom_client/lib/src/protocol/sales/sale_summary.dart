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

abstract class SaleSummary
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SaleSummary._({
    required this.id,
    required this.soldAt,
    required this.currencyCode,
    required this.totalMinor,
    required this.lineCount,
  });

  factory SaleSummary({
    required int id,
    required DateTime soldAt,
    required String currencyCode,
    required int totalMinor,
    required int lineCount,
  }) = _SaleSummaryImpl;

  factory SaleSummary.fromJson(Map<String, dynamic> jsonSerialization) {
    return SaleSummary(
      id: jsonSerialization['id'] as int,
      soldAt: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['soldAt']),
      currencyCode: jsonSerialization['currencyCode'] as String,
      totalMinor: jsonSerialization['totalMinor'] as int,
      lineCount: jsonSerialization['lineCount'] as int,
    );
  }

  int id;

  DateTime soldAt;

  String currencyCode;

  int totalMinor;

  int lineCount;

  /// Returns a shallow copy of this [SaleSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SaleSummary copyWith({
    int? id,
    DateTime? soldAt,
    String? currencyCode,
    int? totalMinor,
    int? lineCount,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SaleSummary',
      'id': id,
      'soldAt': soldAt.toJson(),
      'currencyCode': currencyCode,
      'totalMinor': totalMinor,
      'lineCount': lineCount,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SaleSummary',
      'id': id,
      'soldAt': soldAt.toJson(),
      'currencyCode': currencyCode,
      'totalMinor': totalMinor,
      'lineCount': lineCount,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _SaleSummaryImpl extends SaleSummary {
  _SaleSummaryImpl({
    required int id,
    required DateTime soldAt,
    required String currencyCode,
    required int totalMinor,
    required int lineCount,
  }) : super._(
         id: id,
         soldAt: soldAt,
         currencyCode: currencyCode,
         totalMinor: totalMinor,
         lineCount: lineCount,
       );

  /// Returns a shallow copy of this [SaleSummary]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SaleSummary copyWith({
    int? id,
    DateTime? soldAt,
    String? currencyCode,
    int? totalMinor,
    int? lineCount,
  }) {
    return SaleSummary(
      id: id ?? this.id,
      soldAt: soldAt ?? this.soldAt,
      currencyCode: currencyCode ?? this.currencyCode,
      totalMinor: totalMinor ?? this.totalMinor,
      lineCount: lineCount ?? this.lineCount,
    );
  }
}
