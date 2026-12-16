import '../l10n/gen/app_localizations.dart';
import 'app_exception.dart';

/// Turns any error into a message the user can read, in their language.
extension ErrorMessageL10n on Object {
  String localizedMessage(AppLocalizations l10n) {
    final error = this;
    if (error is! AppException) return l10n.errorGeneric;
    return switch (error) {
      NetworkException() => l10n.errorNetwork,
      NotConfiguredException(:final service) => l10n.errorNotConfigured(service),
      UnsupportedPlatformException() => l10n.errorUnsupportedPlatform,
      SignInFailedException() => l10n.errorSignInFailed,
      PurchaseFailedException() => l10n.errorPurchaseFailed,
      UnknownException() => l10n.errorGeneric,
    };
  }
}
