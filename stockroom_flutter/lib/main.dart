// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'client.dart';
import 'features/session/auth_repository.dart';
import 'screens/sign_in_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final client = await createClient();
  runApp(
    MaterialApp(
      title: 'Stockroom',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff0f766e)),
      ),
      home: SignInScreen(repository: ServerpodAuthRepository(client)),
    ),
  );
}
