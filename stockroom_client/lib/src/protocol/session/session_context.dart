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
import '../membership_role.dart' as _id460rmf;

abstract class SessionContext
    implements _isc.SerializableModel, _isc.ProtocolSerialization {
  SessionContext._({
    required this.membershipId,
    required this.workspaceName,
    required this.currencyCode,
    required this.timeZone,
    required this.role,
  });

  factory SessionContext({
    required int membershipId,
    required String workspaceName,
    required String currencyCode,
    required String timeZone,
    required _id460rmf.MembershipRole role,
  }) = _SessionContextImpl;

  factory SessionContext.fromJson(Map<String, dynamic> jsonSerialization) {
    return SessionContext(
      membershipId: jsonSerialization['membershipId'] as int,
      workspaceName: jsonSerialization['workspaceName'] as String,
      currencyCode: jsonSerialization['currencyCode'] as String,
      timeZone: jsonSerialization['timeZone'] as String,
      role: _id460rmf.MembershipRole.fromJson(
        (jsonSerialization['role'] as String),
      ),
    );
  }

  int membershipId;

  String workspaceName;

  String currencyCode;

  String timeZone;

  _id460rmf.MembershipRole role;

  /// Returns a shallow copy of this [SessionContext]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  SessionContext copyWith({
    int? membershipId,
    String? workspaceName,
    String? currencyCode,
    String? timeZone,
    _id460rmf.MembershipRole? role,
  });
  @override
  Map<String, dynamic> toJson() {
    return {
      '__className__': 'SessionContext',
      'membershipId': membershipId,
      'workspaceName': workspaceName,
      'currencyCode': currencyCode,
      'timeZone': timeZone,
      'role': role.toJson(),
    };
  }

  @override
  Map<String, dynamic> toJsonForProtocol() {
    return {
      '__className__': 'SessionContext',
      'membershipId': membershipId,
      'workspaceName': workspaceName,
      'currencyCode': currencyCode,
      'timeZone': timeZone,
      'role': role.toJson(),
    };
  }

  @override
  String toString() {
    return _isc.SerializationManager.encode(this);
  }
}

class _SessionContextImpl extends SessionContext {
  _SessionContextImpl({
    required int membershipId,
    required String workspaceName,
    required String currencyCode,
    required String timeZone,
    required _id460rmf.MembershipRole role,
  }) : super._(
         membershipId: membershipId,
         workspaceName: workspaceName,
         currencyCode: currencyCode,
         timeZone: timeZone,
         role: role,
       );

  /// Returns a shallow copy of this [SessionContext]
  /// with some or all fields replaced by the given arguments.
  @_isc.useResult
  @override
  SessionContext copyWith({
    int? membershipId,
    String? workspaceName,
    String? currencyCode,
    String? timeZone,
    _id460rmf.MembershipRole? role,
  }) {
    return SessionContext(
      membershipId: membershipId ?? this.membershipId,
      workspaceName: workspaceName ?? this.workspaceName,
      currencyCode: currencyCode ?? this.currencyCode,
      timeZone: timeZone ?? this.timeZone,
      role: role ?? this.role,
    );
  }
}
