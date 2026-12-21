import 'dart:convert';
import 'dart:io' show Platform;
import 'dart:math';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

class SocialAuth {
  SocialAuth._();

  static final SocialAuth instance = SocialAuth._();

  static const String _androidServerClientId =
      '475483346381-a81ikvfsevvnb0acfh0a3cj7ouf1hidh.apps.googleusercontent.com';

  static const String _iosServerClientId =
      '475483346381-kkeu78vcni0sp3tk9rt9gp7qnvbtmk0b.apps.googleusercontent.com';

  void _log(String message) {
    debugPrint('[SocialAuth] $message');
  }

  void _logError(String operation, Object error, StackTrace stackTrace) {
    _log('$operation FAILED');
    _log('Error type: ${error.runtimeType}');
    _log('Error details: $error');
    debugPrintStack(
      label: '[SocialAuth] $operation stack trace',
      stackTrace: stackTrace,
    );
  }

  // ---------------------------------------------------------------------------
  // Nonce helpers (required for Apple Sign-In token verification)
  // ---------------------------------------------------------------------------

  /// Generates a cryptographically secure random nonce string.
  String _generateNonce([int length = 32]) {
    const charset =
        '0123456789ABCDEFGHIJKLMNOPQRSTUVXYZabcdefghijklmnopqrstuvwxyz-._';
    final random = Random.secure();
    return List.generate(
      length,
      (_) => charset[random.nextInt(charset.length)],
    ).join();
  }

  /// Returns the SHA-256 hash of [input] as a hex string.
  String _sha256(String input) {
    return sha256.convert(utf8.encode(input)).toString();
  }

  // ---------------------------------------------------------------------------
  // Google Sign-In
  // ---------------------------------------------------------------------------

  GoogleSignIn get _google {
    final platform = Platform.isIOS
        ? 'iOS'
        : Platform.isAndroid
        ? 'Android'
        : 'Other';

    final serverClientId = Platform.isIOS
        ? _iosServerClientId
        : _androidServerClientId;

    _log('Creating GoogleSignIn instance');
    _log('Platform: $platform');
    _log('Web/server client ID configured: ${serverClientId.isNotEmpty}');
    _log(
      'Client ID suffix: '
      '${serverClientId.length >= 20 ? serverClientId.substring(serverClientId.length - 20) : "too short"}',
    );

    return GoogleSignIn(
      scopes: const ['email', 'profile'],
      serverClientId: serverClientId,
    );
  }

  /// Returns Google ID token, or null if cancelled/failed.
  Future<String?> signInWithGoogle() async {
    _log('========== GOOGLE SIGN-IN START ==========');

    try {
      _log('Step 1: Initializing Google Sign-In');
      final google = _google;

      _log('Step 2: Signing out previous Google session');
      await google.signOut();

      _log('Step 3: Opening Google account picker');
      final account = await google.signIn();

      if (account == null) {
        _log('Sign-in cancelled: account is null');
        return null;
      }

      _log('Step 4: Account selected: ${account.email}');

      _log('Step 5: Fetching authentication tokens');
      final auth = await account.authentication;

      _log('ID token available: ${auth.idToken != null}');
      _log('Access token available: ${auth.accessToken != null}');

      if (auth.idToken == null) {
        _log('WARNING: ID token is null — check Web OAuth client ID config.');
      }

      _log('========== GOOGLE SIGN-IN END ==========');
      return auth.idToken;
    } catch (e, stackTrace) {
      _logError('Google Sign-In', e, stackTrace);
      _log('========== GOOGLE SIGN-IN FAILED ==========');
      return null;
    }
  }

  // ---------------------------------------------------------------------------
  // Apple Sign-In
  // ---------------------------------------------------------------------------

  /// Returns Apple identity token, or null if cancelled/failed/unsupported.
  ///
  /// A nonce is generated and hashed before the request. Apple embeds the
  /// *raw* nonce in the returned identity token, so the backend can hash the
  /// rawNonce it receives and compare it against the token's `nonce` claim.
  ///
  /// NOTE: [rawNonce] must also be sent to your API alongside the identity
  /// token so the backend can perform the verification. If you only return
  /// the token, call [signInWithAppleWithNonce] instead.
  Future<String?> signInWithApple() async {
    final result = await signInWithAppleWithNonce();
    return result?.identityToken;
  }

  /// Same as [signInWithApple], but also returns the raw nonce so it can be
  /// forwarded to your backend for token verification.
  Future<AppleSignInResult?> signInWithAppleWithNonce() async {
    _log('========== APPLE SIGN-IN START ==========');

    if (!Platform.isIOS) {
      _log('Apple Sign-In skipped: current platform is not iOS');
      return null;
    }

    try {
      _log('Step 1: Generating nonce');
      final rawNonce = _generateNonce();
      final hashedNonce = _sha256(rawNonce);

      _log('Step 2: Requesting Apple ID credential');
      final credential = await SignInWithApple.getAppleIDCredential(
        scopes: const [
          AppleIDAuthorizationScopes.email,
          AppleIDAuthorizationScopes.fullName,
        ],
        nonce: hashedNonce,
      );

      _log('Step 3: Apple credential received');
      _log('Identity token available: ${credential.identityToken != null}');
      _log(
        'Authorization code available: '
        '${credential.authorizationCode.isNotEmpty}',
      );
      _log('User identifier available: ${credential.userIdentifier != null}');

      final identityToken = credential.identityToken;
      if (identityToken == null) {
        _log('WARNING: Apple identity token is null');
        return null;
      }

      _log('Apple identity token obtained successfully');
      _log('========== APPLE SIGN-IN END ==========');

      return AppleSignInResult(
        identityToken: identityToken,
        rawNonce: rawNonce,
        authorizationCode: credential.authorizationCode,
        userIdentifier: credential.userIdentifier,
        email: credential.email,
        givenName: credential.givenName,
        familyName: credential.familyName,
      );
    } catch (e, stackTrace) {
      _logError('Apple Sign-In', e, stackTrace);
      _log('========== APPLE SIGN-IN FAILED ==========');
      return null;
    }
  }
}

/// Result of a successful Apple Sign-In.
///
/// [rawNonce] MUST be forwarded to your API so it can verify the
/// `nonce` claim inside [identityToken].
class AppleSignInResult {
  const AppleSignInResult({
    required this.identityToken,
    required this.rawNonce,
    required this.authorizationCode,
    this.userIdentifier,
    this.email,
    this.givenName,
    this.familyName,
  });

  final String identityToken;
  final String rawNonce;
  final String authorizationCode;
  final String? userIdentifier;
  final String? email;
  final String? givenName;
  final String? familyName;
}
