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
import '../sales/sale_line_details.dart' as _ilnh5913;

abstract class SaleDetails
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SaleDetails._({
    required this.id,
    required this.soldAt,
    required this.currencyCode,
    required this.totalMinor,
    required this.lineCount,
    required this.lines,
  });

  factory SaleDetails({
    required int id,
    required DateTime soldAt,
    required String currencyCode,
    required int totalMinor,
    required int lineCount,
    required List<_ilnh5913.SaleLineDetails> lines,
  }) = _SaleDetailsImpl;

  factory SaleDetails.fromJson(Map<String, dynamic> jsonSerialization) {
    return SaleDetails(
      id: jsonSerialization['id'] as int,
      soldAt: _isc.DateTimeJsonExtension.fromJson(jsonSerialization['soldAt']),
      currencyCode: jsonSerialization['currencyCode'] as String,
      totalMinor: jsonSerialization['totalMinor'] as int,
      lineCount: jsonSerialization['lineCount'] as int,
      lines: _iypq7r88.Protocol().deserialize<List<_ilnh5913.SaleLineDetails>>(
        jsonSerialization['lines'],
      ),
    );
  }

  int id;

  DateTime soldAt;

  String currencyCode;

  int totalMinor;

  int lineCount;

  List<_ilnh5913.SaleLineDetails> lines;

  /// Returns a shallow copy of this [SaleDetails]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SaleDetails copyWith({
    int? id,
    DateTime? soldAt,
    String? currencyCode,
    int? totalMinor,
    int? lineCount,
    List<_ilnh5913.SaleLineDetails>? lines,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SaleDetails',
      'id': id,
      'soldAt': soldAt.toJson(),
      'currencyCode': currencyCode,
      'totalMinor': totalMinor,
      'lineCount': lineCount,
      'lines': lines.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SaleDetails',
      'id': id,
      'soldAt': soldAt.toJson(),
      'currencyCode': currencyCode,
      'totalMinor': totalMinor,
      'lineCount': lineCount,
      'lines': lines.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _SaleDetailsImpl extends SaleDetails {
  _SaleDetailsImpl({
    required int id,
    required DateTime soldAt,
    required String currencyCode,
    required int totalMinor,
    required int lineCount,
    required List<_ilnh5913.SaleLineDetails> lines,
  }) : super._(
         id: id,
         soldAt: soldAt,
         currencyCode: currencyCode,
         totalMinor: totalMinor,
         lineCount: lineCount,
         lines: lines,
       );

  /// Returns a shallow copy of this [SaleDetails]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SaleDetails copyWith({
    int? id,
    DateTime? soldAt,
    String? currencyCode,
    int? totalMinor,
    int? lineCount,
    List<_ilnh5913.SaleLineDetails>? lines,
  }) {
    return SaleDetails(
      id: id ?? this.id,
      soldAt: soldAt ?? this.soldAt,
      currencyCode: currencyCode ?? this.currencyCode,
      totalMinor: totalMinor ?? this.totalMinor,
      lineCount: lineCount ?? this.lineCount,
      lines: lines ?? this.lines.map((e0) => e0.copyWith()).toList(),
    );
  }
}
