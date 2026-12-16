/// Typed errors thrown by repositories and shown by the UI.
///
/// Repositories catch SDK exceptions and rethrow one of these, so screens never
/// depend on Supabase/Firebase/RevenueCat error types. Turn one into user-facing
/// text with `error.localizedMessage(context.l10n)` (see app_exception_l10n.dart).
sealed class AppException implements Exception {
  const AppException([this.details]);

  /// Developer-facing details for logs. Never shown to users.
  final String? details;

  @override
  String toString() => '$runtimeType${details == null ? '' : ': $details'}';
}

/// No connection, or the request timed out.
class NetworkException extends AppException {
  const NetworkException([super.details]);
}

/// A service is missing its keys in keys.json (e.g. Firebase, RevenueCat).
class NotConfiguredException extends AppException {
  const NotConfiguredException(this.service) : super(service);
  final String service;
}

/// The action is not available on this platform (e.g. Apple sign-in on Android).
class UnsupportedPlatformException extends AppException {
  const UnsupportedPlatformException([super.details]);
}

/// Sign-in failed for a reason other than the user cancelling.
class SignInFailedException extends AppException {
  const SignInFailedException([super.details]);
}

/// A purchase or restore failed for a reason other than the user cancelling.
class PurchaseFailedException extends AppException {
  const PurchaseFailedException([super.details]);
}

/// Anything else.
class UnknownException extends AppException {
  const UnknownException([super.details]);
}
