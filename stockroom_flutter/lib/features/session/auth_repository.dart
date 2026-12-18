import 'package:flutter/foundation.dart';
import 'package:serverpod_auth_idp_client/serverpod_auth_idp_client.dart'
    show EmailAccountLoginException, EmailAccountLoginExceptionReason;
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:stockroom_client/stockroom_client.dart';

typedef Member = ({int id, String workspace, String role});

enum AuthFailure {
  credentials,
  throttled,
  denied,
  expired,
  unavailable,
  logout,
}

abstract interface class AuthRepository {
  Listenable get changes;
  String? get identity;
  Future<void> restore();
  Future<void> signIn(String email, String password);
  Future<Member> currentMember();
  Future<void> signOut();
}

class ServerpodAuthRepository implements AuthRepository {
  final Client client;
  ServerpodAuthRepository(this.client);

  @override
  Listenable get changes => client.auth.authInfoListenable;
  @override
  String? get identity => client.auth.authInfo?.authUserId.toString();

  @override
  Future<void> restore() async {
    await client.auth.restore();
    if (identity == null) return;
    final valid = await client.auth.validateAuthentication();
    if (identity == null) throw AuthFailure.expired;
    if (!valid) throw AuthFailure.unavailable;
  }

  @override
  Future<void> signIn(String email, String password) async {
    try {
      final result = await client.emailIdp.login(
        email: email,
        password: password,
      );
      await client.auth.updateSignedInUser(result);
    } on EmailAccountLoginException catch (e) {
      throw switch (e.reason) {
        EmailAccountLoginExceptionReason.invalidCredentials =>
          AuthFailure.credentials,
        EmailAccountLoginExceptionReason.tooManyAttempts =>
          AuthFailure.throttled,
        _ => AuthFailure.unavailable,
      };
    }
  }

  @override
  Future<Member> currentMember() async {
    try {
      final m = await client.session.me();
      return (
        id: m.membershipId,
        workspace: m.workspaceName,
        role: m.role.name,
      );
    } on AccessDenied {
      throw AuthFailure.denied;
    } on ServerpodClientForbidden {
      throw AuthFailure.denied;
    } on ServerpodClientUnauthorized {
      await client.auth.updateSignedInUser(null);
      throw AuthFailure.expired;
    }
  }

  @override
  Future<void> signOut() async {
    if (!await client.auth.signOutDevice()) throw AuthFailure.logout;
  }
}
