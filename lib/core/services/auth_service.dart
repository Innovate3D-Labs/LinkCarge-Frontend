import 'package:flutter_appauth/flutter_appauth.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import '../constants/app_config.dart';

/// Handles Tesla OAuth authentication
class AuthService {
  final FlutterAppAuth _appAuth = const FlutterAppAuth();
  final FlutterSecureStorage _secureStorage = const FlutterSecureStorage();

  static const String _accessTokenKey = 'access_token';
  static const String _refreshTokenKey = 'refresh_token';
  static const String _tokenExpiryKey = 'token_expiry';

  /// Authenticate with Tesla OAuth
  Future<AuthResult> loginWithTesla() async {
    try {
      final AuthorizationTokenResponse? result =
          await _appAuth.authorizeAndExchangeCode(
        AuthorizationTokenRequest(
          AppConfig.teslaClientId,
          AppConfig.teslaRedirectUri,
          serviceConfiguration: const AuthorizationServiceConfiguration(
            authorizationEndpoint: '${AppConfig.teslaAuthUrl}/authorize',
            tokenEndpoint: '${AppConfig.teslaAuthUrl}/token',
          ),
          scopes: AppConfig.teslaScopes,
          promptValues: ['login'],
        ),
      );

      if (result != null) {
        await _storeTokens(
          accessToken: result.accessToken!,
          refreshToken: result.refreshToken,
          expiresIn: result.accessTokenExpirationDateTime,
        );

        return AuthResult(
          success: true,
          accessToken: result.accessToken!,
          refreshToken: result.refreshToken,
        );
      }

      return AuthResult(
        success: false,
        error: 'Authentication cancelled',
      );
    } catch (e) {
      return AuthResult(
        success: false,
        error: 'Authentication failed: ${e.toString()}',
      );
    }
  }

  /// Get stored access token
  Future<String?> getAccessToken() async {
    return await _secureStorage.read(key: _accessTokenKey);
  }

  /// Get stored refresh token
  Future<String?> getRefreshToken() async {
    return await _secureStorage.read(key: _refreshTokenKey);
  }

  /// Check if user is authenticated
  Future<bool> isAuthenticated() async {
    final token = await getAccessToken();
    if (token == null) return false;

    final expiryStr = await _secureStorage.read(key: _tokenExpiryKey);
    if (expiryStr == null) return true;

    final expiry = DateTime.parse(expiryStr);
    return DateTime.now().isBefore(expiry);
  }

  /// Refresh access token
  Future<AuthResult> refreshAccessToken() async {
    try {
      final refreshToken = await getRefreshToken();
      if (refreshToken == null) {
        return AuthResult(
          success: false,
          error: 'No refresh token available',
        );
      }

      final TokenResponse? result = await _appAuth.token(
        TokenRequest(
          AppConfig.teslaClientId,
          AppConfig.teslaRedirectUri,
          serviceConfiguration: const AuthorizationServiceConfiguration(
            authorizationEndpoint: '${AppConfig.teslaAuthUrl}/authorize',
            tokenEndpoint: '${AppConfig.teslaAuthUrl}/token',
          ),
          refreshToken: refreshToken,
        ),
      );

      if (result != null) {
        await _storeTokens(
          accessToken: result.accessToken!,
          refreshToken: result.refreshToken ?? refreshToken,
          expiresIn: result.accessTokenExpirationDateTime,
        );

        return AuthResult(
          success: true,
          accessToken: result.accessToken!,
          refreshToken: result.refreshToken ?? refreshToken,
        );
      }

      return AuthResult(
        success: false,
        error: 'Token refresh failed',
      );
    } catch (e) {
      return AuthResult(
        success: false,
        error: 'Token refresh failed: ${e.toString()}',
      );
    }
  }

  /// Logout user
  Future<void> logout() async {
    await _secureStorage.delete(key: _accessTokenKey);
    await _secureStorage.delete(key: _refreshTokenKey);
    await _secureStorage.delete(key: _tokenExpiryKey);
  }

  /// Store tokens securely
  Future<void> _storeTokens({
    required String accessToken,
    String? refreshToken,
    DateTime? expiresIn,
  }) async {
    await _secureStorage.write(key: _accessTokenKey, value: accessToken);
    if (refreshToken != null) {
      await _secureStorage.write(key: _refreshTokenKey, value: refreshToken);
    }
    if (expiresIn != null) {
      await _secureStorage.write(
        key: _tokenExpiryKey,
        value: expiresIn.toIso8601String(),
      );
    }
  }
}

/// Authentication result
class AuthResult {
  final bool success;
  final String? accessToken;
  final String? refreshToken;
  final String? error;

  AuthResult({
    required this.success,
    this.accessToken,
    this.refreshToken,
    this.error,
  });
}

