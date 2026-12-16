import '../entities/plan.dart';

/// In-app purchases and the premium entitlement (RevenueCat in `data/`).
abstract interface class PurchasesRepository {
  /// False when the RevenueCat keys are not set. Everything else then no-ops.
  bool get isConfigured;

  /// Whether the user currently has premium.
  Future<bool> isPremium();

  /// Emits when premium status changes (purchase, restore, renewal, expiry).
  Stream<bool> get premiumChanges;

  /// The plans of the current offering, in the order set in RevenueCat.
  Future<List<Plan>> getPlans();

  /// Buys [plan]. Returns true if the user now has premium, false if they cancelled.
  Future<bool> purchase(Plan plan);

  /// Restores earlier purchases. Returns true if the user now has premium.
  Future<bool> restore();

  /// Links purchases to the signed-in user (called by identitySyncProvider).
  Future<void> logIn(String userId);

  /// Back to an anonymous RevenueCat user after sign-out.
  Future<void> logOut();
}
