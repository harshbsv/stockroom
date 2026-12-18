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
import '../sales/cart_line_input.dart' as _ionx2969;

abstract class SaleCommand
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SaleCommand._({
    required this.requestId,
    required this.lines,
  });

  factory SaleCommand({
    required String requestId,
    required List<_ionx2969.CartLineInput> lines,
  }) = _SaleCommandImpl;

  factory SaleCommand.fromJson(Map<String, dynamic> jsonSerialization) {
    return SaleCommand(
      requestId: jsonSerialization['requestId'] as String,
      lines: _iypq7r88.Protocol().deserialize<List<_ionx2969.CartLineInput>>(
        jsonSerialization['lines'],
      ),
    );
  }

  String requestId;

  List<_ionx2969.CartLineInput> lines;

  /// Returns a shallow copy of this [SaleCommand]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SaleCommand copyWith({
    String? requestId,
    List<_ionx2969.CartLineInput>? lines,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SaleCommand',
      'requestId': requestId,
      'lines': lines.toJson(valueToJson: (v) => v.toJson()),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SaleCommand',
      'requestId': requestId,
      'lines': lines.toJson(valueToJson: (v) => v.toJsonForProtocol()),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _SaleCommandImpl extends SaleCommand {
  _SaleCommandImpl({
    required String requestId,
    required List<_ionx2969.CartLineInput> lines,
  }) : super._(
         requestId: requestId,
         lines: lines,
       );

  /// Returns a shallow copy of this [SaleCommand]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SaleCommand copyWith({
    String? requestId,
    List<_ionx2969.CartLineInput>? lines,
  }) {
    return SaleCommand(
      requestId: requestId ?? this.requestId,
      lines: lines ?? this.lines.map((e0) => e0.copyWith()).toList(),
    );
  }
}
