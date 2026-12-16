import '../entities/app_user.dart';

/// Authentication, independent of the backend.
///
/// The implementation lives in `data/auth_repository_impl.dart` (Firebase here,
/// Supabase in the other template). Methods throw only `AppException` subtypes.
abstract interface class AuthRepository {
  /// The current user, or null when signed out. Synchronous, so the router can
  /// decide where to go on the very first frame.
  AppUser? get currentUser;

  /// Emits whenever the user signs in, signs out, or their profile changes.
  Stream<AppUser?> get userChanges;

  /// Native Google sign-in. Returns null when the user cancels.
  Future<AppUser?> signInWithGoogle();

  /// Native Apple sign-in (iOS only). Returns null when the user cancels.
  Future<AppUser?> signInWithApple();

  /// Whether to show the Apple button on this device.
  bool get isAppleSignInAvailable;

  Future<void> signOut();
}
