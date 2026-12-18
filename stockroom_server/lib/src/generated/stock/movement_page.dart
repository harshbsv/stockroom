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
import '../stock/movement_result.dart' as _ia7xlv9p;

abstract class MovementPage
    implements _is.SerializableModel, _is.ProtocolSerialization {
  MovementPage._({
    required this.items,
    required this.hasMore,
  });

  factory MovementPage({
    required List<_ia7xlv9p.MovementResult> items,
    required bool hasMore,
  }) = _MovementPageImpl;

  factory MovementPage.fromJson(Map<String, dynamic> jsonSerialization) {
    return MovementPage(
      items: _itwvhbqu.Protocol().deserialize<List<_ia7xlv9p.MovementResult>>(
        jsonSerialization['items'],
      ),
      hasMore: _is.BoolJsonExtension.fromJson(jsonSerialization['hasMore']),
    );
  }

  List<_ia7xlv9p.MovementResult> items;

  bool hasMore;

  /// Returns a shallow copy of this [MovementPage]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  MovementPage copyWith({
    List<_ia7xlv9p.MovementResult>? items,
    bool? hasMore,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'MovementPage',
      'items': items.toJson(valueToJson: (v) => v.toJson()),
      'hasMore': hasMore,
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'MovementPage',
      'items': items.toJson(valueToJson: (v) => v.toJsonForProtocol()),
      'hasMore': hasMore,
    };
  }

  @override
  String toString() {
    return _is.SerializationManager.encode(this);
  }
}

class _MovementPageImpl extends MovementPage {
  _MovementPageImpl({
    required List<_ia7xlv9p.MovementResult> items,
    required bool hasMore,
  }) : super._(
         items: items,
         hasMore: hasMore,
       );

  /// Returns a shallow copy of this [MovementPage]
  /// with some or all fields replaced by the given arguments.
  @_is.useResult
  @override
  MovementPage copyWith({
    List<_ia7xlv9p.MovementResult>? items,
    bool? hasMore,
  }) {
    return MovementPage(
      items: items ?? this.items.map((e0) => e0.copyWith()).toList(),
      hasMore: hasMore ?? this.hasMore,
    );
  }
}
