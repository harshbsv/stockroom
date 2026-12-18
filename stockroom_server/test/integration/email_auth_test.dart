import 'package:serverpod/serverpod.dart';
import 'package:serverpod_auth_idp_server/core.dart';
import 'package:serverpod_auth_idp_server/providers/email.dart';
import 'package:test/test.dart';

import 'test_tools/serverpod_test_tools.dart';

void main() {
  withServerpod('Serverpod email and JWT', (sessions, endpoints) {
    test(
      'rejects incorrect credentials and authenticates the account owner',
      () async {
        AuthServices.set(
          tokenManagerBuilders: [JwtConfigFromPasswords()],
          identityProviderBuilders: [
            ServerpodCloudEmailIdpConfig(appDisplayName: 'Stockroom'),
          ],
        );
        final auth = AuthServices.instance;
        final session = sessions.build();
        const email = 'fixture@stockroom.example';
        final password = const Uuid().v4();
        final user = await auth.authUsers.create(session);
        await auth.emailIdp.admin.createEmailAuthentication(
          session,
          authUserId: user.id,
          email: email,
          password: password,
        );
        await expectLater(
          endpoints.emailIdp.login(
            sessions,
            email: email,
            password: const Uuid().v4(),
          ),
          throwsA(
            isA<EmailAccountLoginException>().having(
              (e) => e.reason,
              'reason',
              EmailAccountLoginExceptionReason.invalidCredentials,
            ),
          ),
        );
        final result = await endpoints.emailIdp.login(
          sessions,
          email: email,
          password: password,
        );
        expect(result.authUserId, user.id);
      },
    );
  }, rollbackDatabase: RollbackDatabase.disabled);
}
