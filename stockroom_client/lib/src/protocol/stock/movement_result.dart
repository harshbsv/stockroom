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
import '../stock/movement_type.dart' as _i5r1t5hy;

abstract class MovementResult
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  MovementResult._({
    required this.id,
    required this.productId,
    required this.actorMembershipId,
    required this.type,
    required this.quantityDelta,
    required this.quantityBefore,
    required this.quantityAfter,
    this.reason,
    required this.createdAt,
  });

  factory MovementResult({
    required int id,
    required int productId,
    required int actorMembershipId,
    required _i5r1t5hy.MovementType type,
    required int quantityDelta,
    required int quantityBefore,
    required int quantityAfter,
    String? reason,
    required DateTime createdAt,
  }) = _MovementResultImpl;

  factory MovementResult.fromJson(Map<String, dynamic> jsonSerialization) {
    return MovementResult(
      id: jsonSerialization['id'] as int,
      productId: jsonSerialization['productId'] as int,
      actorMembershipId: jsonSerialization['actorMembershipId'] as int,
      type: _i5r1t5hy.MovementType.fromJson(
        (jsonSerialization['type'] as String),
      ),
      quantityDelta: jsonSerialization['quantityDelta'] as int,
      quantityBefore: jsonSerialization['quantityBefore'] as int,
      quantityAfter: jsonSerialization['quantityAfter'] as int,
      reason: jsonSerialization['reason'] as String?,
      createdAt: _isc.DateTimeJsonExtension.fromJson(
        jsonSerialization['createdAt'],
      ),
    );
  }

  int id;

  int productId;

  int actorMembershipId;

  _i5r1t5hy.MovementType type;

  int quantityDelta;

  int quantityBefore;

  int quantityAfter;

  String? reason;

  DateTime createdAt;

  /// Returns a shallow copy of this [MovementResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  MovementResult copyWith({
    int? id,
    int? productId,
    int? actorMembershipId,
    _i5r1t5hy.MovementType? type,
    int? quantityDelta,
    int? quantityBefore,
    int? quantityAfter,
    String? reason,
    DateTime? createdAt,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MovementResult',
      'id': id,
      'productId': productId,
      'actorMembershipId': actorMembershipId,
      'type': type.toJson(),
      'quantityDelta': quantityDelta,
      'quantityBefore': quantityBefore,
      'quantityAfter': quantityAfter,
      if (reason != null) 'reason': reason,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MovementResult',
      'id': id,
      'productId': productId,
      'actorMembershipId': actorMembershipId,
      'type': type.toJson(),
      'quantityDelta': quantityDelta,
      'quantityBefore': quantityBefore,
      'quantityAfter': quantityAfter,
      if (reason != null) 'reason': reason,
      'createdAt': createdAt.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _Undefined {}

class _MovementResultImpl extends MovementResult {
  _MovementResultImpl({
    required int id,
    required int productId,
    required int actorMembershipId,
    required _i5r1t5hy.MovementType type,
    required int quantityDelta,
    required int quantityBefore,
    required int quantityAfter,
    String? reason,
    required DateTime createdAt,
  }) : super._(
         id: id,
         productId: productId,
         actorMembershipId: actorMembershipId,
         type: type,
         quantityDelta: quantityDelta,
         quantityBefore: quantityBefore,
         quantityAfter: quantityAfter,
         reason: reason,
         createdAt: createdAt,
       );

  /// Returns a shallow copy of this [MovementResult]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  MovementResult copyWith({
    int? id,
    int? productId,
    int? actorMembershipId,
    _i5r1t5hy.MovementType? type,
    int? quantityDelta,
    int? quantityBefore,
    int? quantityAfter,
    Object? reason = _Undefined,
    DateTime? createdAt,
  }) {
    return MovementResult(
      id: id ?? this.id,
      productId: productId ?? this.productId,
      actorMembershipId: actorMembershipId ?? this.actorMembershipId,
      type: type ?? this.type,
      quantityDelta: quantityDelta ?? this.quantityDelta,
      quantityBefore: quantityBefore ?? this.quantityBefore,
      quantityAfter: quantityAfter ?? this.quantityAfter,
      reason: reason is String? ? reason : this.reason,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
