import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../data/revenuecat_purchases_repository.dart';
import '../../domain/entities/plan.dart';

part 'purchases_providers.g.dart';

/// Whether the user has premium. Gate features with:
///
///   final isPremium = ref.watch(isPremiumProvider).value ?? false;
@Riverpod(keepAlive: true)
Stream<bool> isPremium(Ref ref) async* {
  final repository = ref.watch(purchasesRepositoryProvider);
  yield await repository.isPremium();
  yield* repository.premiumChanges;
}

/// The plans shown on the paywall.
@riverpod
Future<List<Plan>> paywallPlans(Ref ref) => ref.watch(purchasesRepositoryProvider).getPlans();
