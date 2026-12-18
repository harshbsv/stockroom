import 'package:flutter/foundation.dart';
import 'package:serverpod_auth_idp_flutter/serverpod_auth_idp_flutter.dart';
import 'package:serverpod_flutter/serverpod_flutter.dart';
import 'package:stockroom_client/stockroom_client.dart';

Future<Client> createClient() async {
  final client = Client(await getServerUrl());
  if (kIsWeb) client.cookieAuth = true;
  return client
    ..connectivityMonitor = FlutterConnectivityMonitor()
    ..authSessionManager = FlutterAuthSessionManager();
}
