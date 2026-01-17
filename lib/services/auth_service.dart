import 'package:aad_oauth/aad_oauth.dart';
import 'package:aad_oauth/model/config.dart';
import 'package:flutter/material.dart';
import '../main.dart';

class AuthService {
  // TODO: Replace with user's Client ID
  static const String clientId = 'YOUR_CLIENT_ID_HERE'; 

  static final Config config = Config(
    tenant: 'common',
    clientId: clientId,
    scope: 'User.Read Files.ReadWrite.AppFolder',
    redirectUri: 'http://localhost:8080',
    navigatorKey: navigatorKey,
    loader: const Center(child: CircularProgressIndicator()),
  );
  
  final AadOAuth oauth = AadOAuth(config);

  Future<void> login() async {
    try {
      await oauth.login();
    } catch (e) {
      debugPrint('Login failed: $e');
    }
  }

  Future<void> logout() async {
    await oauth.logout();
  }

  Future<String?> getAccessToken() async {
    return await oauth.getAccessToken();
  }
  
  Future<bool> get hasCachedAccountMethod async => await oauth.hasCachedAccountInformation;
}
