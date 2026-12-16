import 'dart:io';

import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/env.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/logging/app_logger.dart';
import '../domain/entities/app_user.dart';
import '../domain/repositories/auth_repository.dart';

part 'auth_repository_impl.g.dart';

/// Firebase implementation of [AuthRepository].
///
/// This is the only file in the app that knows auth is Firebase.
/// - Google: native google_sign_in sheet → ID token → `GoogleAuthProvider.credential`.
/// - Apple: FlutterFire's own `AppleAuthProvider` (it handles the nonce and the
///   user's name), so no sign_in_with_apple package is needed.
class FirebaseAuthRepository implements AuthRepository {
  FirebaseAuthRepository();

  /// Null until `flutterfire configure` has been run (see README → Firebase).
  FirebaseAuth? get _auth => Firebase.apps.isNotEmpty ? FirebaseAuth.instance : null;

  FirebaseAuth get _requireAuth => _auth ?? (throw const NotConfiguredException('Firebase'));

  @override
  AppUser? get currentUser => _toAppUser(_auth?.currentUser);

  /// `userChanges` (not just `authStateChanges`) so profile updates such as the
  /// display name also reach the app.
  @override
  Stream<AppUser?> get userChanges => _auth?.userChanges().map(_toAppUser) ?? const Stream.empty();

  // --- Google -----------------------------------------------------------------

  Future<void>? _googleInit;

  /// google_sign_in v7 must be initialized exactly once.
  Future<void> _initGoogle() => _googleInit ??= GoogleSignIn.instance.initialize(
    // iOS client id. Null falls back to GIDClientID in Info.plist.
    clientId: Platform.isIOS && Env.isSet(Env.googleIosClientId) ? Env.googleIosClientId : null,
    // Web client id (Firebase → Authentication → Google → Web SDK configuration).
    // Needed on Android to get an ID token.
    serverClientId: Env.googleWebClientId,
  );

  @override
  Future<AppUser?> signInWithGoogle() => _guard(() async {
    final auth = _requireAuth;
    if (!Env.hasGoogleSignIn) throw const NotConfiguredException('Google Sign-In');
    await _initGoogle();

    final GoogleSignInAccount account;
    try {
      account = await GoogleSignIn.instance.authenticate();
    } on GoogleSignInException catch (e) {
      if (e.code == GoogleSignInExceptionCode.canceled) return null;
      rethrow;
    }

    final idToken = account.authentication.idToken;
    if (idToken == null) throw const SignInFailedException('Google returned no ID token');

    final result = await auth.signInWithCredential(GoogleAuthProvider.credential(idToken: idToken));
    return _toAppUser(result.user);
  });

  // --- Apple ------------------------------------------------------------------

  @override
  bool get isAppleSignInAvailable => Platform.isIOS;

  @override
  Future<AppUser?> signInWithApple() => _guard(() async {
    final auth = _requireAuth;
    if (!isAppleSignInAvailable) throw const UnsupportedPlatformException('Apple sign-in is iOS only');

    final provider = AppleAuthProvider()
      ..addScope('email')
      ..addScope('name');
    try {
      final result = await auth.signInWithProvider(provider);
      return _toAppUser(result.user);
    } on FirebaseAuthException catch (e) {
      // The user closed the Apple sheet.
      if (e.code == 'canceled' || e.code == 'web-context-canceled') return null;
      rethrow;
    }
  });

  // --- Sign out ---------------------------------------------------------------

  @override
  Future<void> signOut() => _guard(() async {
    await _auth?.signOut();
    // Also sign out of Google, so the account picker shows next time.
    if (_googleInit != null) await GoogleSignIn.instance.signOut();
  });

  // --- Helpers ----------------------------------------------------------------

  /// Turns SDK errors into [AppException]s.
  Future<T> _guard<T>(Future<T> Function() action) async {
    try {
      return await action();
    } on AppException {
      rethrow;
    } on SocketException catch (e) {
      throw NetworkException(e.message);
    } on FirebaseAuthException catch (e, s) {
      if (e.code == 'network-request-failed') throw NetworkException(e.message);
      AppLogger.e('Firebase auth error (${e.code})', e, s);
      throw SignInFailedException(e.message);
    } catch (e, s) {
      AppLogger.e('Sign-in error', e, s);
      throw SignInFailedException(e.toString());
    }
  }

  static AppUser? _toAppUser(User? user) {
    if (user == null) return null;
    return AppUser(id: user.uid, email: user.email, displayName: user.displayName, photoUrl: user.photoURL);
  }
}

@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) => FirebaseAuthRepository();
