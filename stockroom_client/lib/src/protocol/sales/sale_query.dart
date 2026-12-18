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

abstract class SaleQuery
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SaleQuery._({
    this.from,
    this.until,
    int? offset,
    int? limit,
  }) : offset = offset ?? 0,
       limit = limit ?? 25;

  factory SaleQuery({
    DateTime? from,
    DateTime? until,
    int? offset,
    int? limit,
  }) = _SaleQueryImpl;

  factory SaleQuery.fromJson(Map<String, dynamic> jsonSerialization) {
    return SaleQuery(
      from: jsonSerialization['from'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['from']),
      until: jsonSerialization['until'] == null
          ? null
          : _isc.DateTimeJsonExtension.fromJson(jsonSerialization['until']),
      offset: jsonSerialization['offset'] as int?,
      limit: jsonSerialization['limit'] as int?,
    );
  }

  DateTime? from;

  DateTime? until;

  int offset;

  int limit;

  /// Returns a shallow copy of this [SaleQuery]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SaleQuery copyWith({
    DateTime? from = const _isc.$UndefinedDateTime(),
    DateTime? until = const _isc.$UndefinedDateTime(),
    int? offset,
    int? limit,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SaleQuery',
      if (from != null) 'from': from?.toJson(),
      if (until != null) 'until': until?.toJson(),
      'offset': offset,
      'limit': limit,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SaleQuery',
      if (from != null) 'from': from?.toJson(),
      if (until != null) 'until': until?.toJson(),
      'offset': offset,
      'limit': limit,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _SaleQueryImpl extends SaleQuery {
  _SaleQueryImpl({
    DateTime? from,
    DateTime? until,
    int? offset,
    int? limit,
  }) : super._(
         from: from,
         until: until,
         offset: offset,
         limit: limit,
       );

  /// Returns a shallow copy of this [SaleQuery]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SaleQuery copyWith({
    DateTime? from = const _isc.$UndefinedDateTime(),
    DateTime? until = const _isc.$UndefinedDateTime(),
    int? offset,
    int? limit,
  }) {
    return SaleQuery(
      from: from is _isc.UndefinedSentinel ? this.from : from,
      until: until is _isc.UndefinedSentinel ? this.until : until,
      offset: offset ?? this.offset,
      limit: limit ?? this.limit,
    );
  }
}
