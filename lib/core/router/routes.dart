/// Every route path in one place. Navigate with `context.go(Routes.settings)`
/// or `context.push(Routes.paywall)`.
abstract final class Routes {
  static const home = '/';
  static const signIn = '/sign-in';
  static const settings = '/settings';
  static const paywall = '/paywall';
  static const feedback = '/feedback';
}
