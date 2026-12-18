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

abstract class AdjustmentCommand
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  AdjustmentCommand._({
    required this.productId,
    required this.requestId,
    required this.delta,
    required this.reason,
  });

  factory AdjustmentCommand({
    required int productId,
    required String requestId,
    required int delta,
    required String reason,
  }) = _AdjustmentCommandImpl;

  factory AdjustmentCommand.fromJson(Map<String, dynamic> jsonSerialization) {
    return AdjustmentCommand(
      productId: jsonSerialization['productId'] as int,
      requestId: jsonSerialization['requestId'] as String,
      delta: jsonSerialization['delta'] as int,
      reason: jsonSerialization['reason'] as String,
    );
  }

  int productId;

  String requestId;

  int delta;

  String reason;

  /// Returns a shallow copy of this [AdjustmentCommand]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  AdjustmentCommand copyWith({
    int? productId,
    String? requestId,
    int? delta,
    String? reason,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'AdjustmentCommand',
      'productId': productId,
      'requestId': requestId,
      'delta': delta,
      'reason': reason,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'AdjustmentCommand',
      'productId': productId,
      'requestId': requestId,
      'delta': delta,
      'reason': reason,
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _AdjustmentCommandImpl extends AdjustmentCommand {
  _AdjustmentCommandImpl({
    required int productId,
    required String requestId,
    required int delta,
    required String reason,
  }) : super._(
         productId: productId,
         requestId: requestId,
         delta: delta,
         reason: reason,
       );

  /// Returns a shallow copy of this [AdjustmentCommand]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  AdjustmentCommand copyWith({
    int? productId,
    String? requestId,
    int? delta,
    String? reason,
  }) {
    return AdjustmentCommand(
      productId: productId ?? this.productId,
      requestId: requestId ?? this.requestId,
      delta: delta ?? this.delta,
      reason: reason ?? this.reason,
    );
  }
}
