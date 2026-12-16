import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/config/app_config.dart';
import '../../../core/config/env.dart';
import '../../../core/errors/app_exception.dart';
import '../../../core/logging/app_logger.dart';
import '../domain/entities/plan.dart';
import '../domain/repositories/purchases_repository.dart';

part 'revenuecat_purchases_repository.g.dart';

/// RevenueCat implementation of [PurchasesRepository].
///
/// Premium = the [AppConfig.premiumEntitlementId] entitlement is active.
class RevenueCatPurchasesRepository implements PurchasesRepository {
  bool _configured = false;
  final _premiumChanges = StreamController<bool>.broadcast();

  /// Packages from the last [getPlans], so [purchase] can find the store package for a [Plan].
  final _packages = <String, Package>{};

  /// Called once in main.dart before runApp. Skipped when the key for this platform is missing.
  Future<void> configure() async {
    final apiKey = Platform.isIOS ? Env.revenueCatIosApiKey : Env.revenueCatAndroidApiKey;
    if (!Env.isSet(apiKey)) return;

    await Purchases.setLogLevel(kDebugMode ? LogLevel.debug : LogLevel.warn);
    // Starts with an anonymous user; identitySyncProvider calls logIn after sign-in.
    await Purchases.configure(PurchasesConfiguration(apiKey));
    Purchases.addCustomerInfoUpdateListener((info) => _premiumChanges.add(_hasPremium(info)));
    _configured = true;
  }

  @override
  bool get isConfigured => _configured;

  @override
  Stream<bool> get premiumChanges => _premiumChanges.stream;

  @override
  Future<bool> isPremium() async {
    if (!_configured) return false;
    try {
      return _hasPremium(await Purchases.getCustomerInfo());
    } catch (error, stackTrace) {
      AppLogger.e('Could not read customer info', error, stackTrace);
      return false;
    }
  }

  @override
  Future<List<Plan>> getPlans() async {
    if (!_configured) throw const NotConfiguredException('RevenueCat');
    final offering = (await Purchases.getOfferings()).current;
    _packages
      ..clear()
      ..addEntries((offering?.availablePackages ?? []).map((p) => MapEntry(p.identifier, p)));
    return [
      for (final package in _packages.values)
        Plan(
          id: package.identifier,
          title: package.storeProduct.title,
          price: package.storeProduct.priceString,
          period: _period(package.packageType),
        ),
    ];
  }

  @override
  Future<bool> purchase(Plan plan) async {
    final package = _packages[plan.id];
    if (!_configured || package == null) throw const NotConfiguredException('RevenueCat');
    try {
      final result = await Purchases.purchase(PurchaseParams.package(package));
      return _hasPremium(result.customerInfo);
    } on PlatformException catch (e) {
      if (PurchasesErrorHelper.getErrorCode(e) == PurchasesErrorCode.purchaseCancelledError) return false;
      AppLogger.e('Purchase failed', e);
      throw PurchaseFailedException(e.message);
    }
  }

  @override
  Future<bool> restore() async {
    if (!_configured) throw const NotConfiguredException('RevenueCat');
    try {
      return _hasPremium(await Purchases.restorePurchases());
    } on PlatformException catch (e) {
      AppLogger.e('Restore failed', e);
      throw PurchaseFailedException(e.message);
    }
  }

  @override
  Future<void> logIn(String userId) async {
    if (!_configured) return;
    await Purchases.logIn(userId);
  }

  @override
  Future<void> logOut() async {
    // logOut throws for an anonymous user, so only call it for a logged-in one.
    if (!_configured || await Purchases.isAnonymous) return;
    await Purchases.logOut();
  }

  static bool _hasPremium(CustomerInfo info) => info.entitlements.active.containsKey(AppConfig.premiumEntitlementId);

  static PlanPeriod _period(PackageType type) => switch (type) {
    PackageType.weekly => PlanPeriod.weekly,
    PackageType.monthly => PlanPeriod.monthly,
    PackageType.annual => PlanPeriod.annual,
    PackageType.lifetime => PlanPeriod.lifetime,
    _ => PlanPeriod.other,
  };
}

/// Created and configured in main.dart, passed in with an override.
@Riverpod(keepAlive: true)
PurchasesRepository purchasesRepository(Ref ref) =>
    throw UnimplementedError('purchasesRepositoryProvider is overridden in main.dart');
