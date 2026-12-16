/// How long a plan lasts. The paywall turns this into localized text.
enum PlanPeriod { weekly, monthly, annual, lifetime, other }

/// One purchasable option on the paywall (a RevenueCat "package").
class Plan {
  const Plan({required this.id, required this.title, required this.price, required this.period});

  /// RevenueCat package identifier, e.g. `$rc_monthly`.
  final String id;

  /// Product name from the store.
  final String title;

  /// Localized price from the store, e.g. "₹299.00" or "$4.99".
  final String price;

  final PlanPeriod period;
}
