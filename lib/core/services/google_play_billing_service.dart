import 'dart:async';
import 'dart:ui';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../theme/syncognix_theme.dart';
import '../widgets/syncognix_widgets.dart';
import 'app_services.dart';

/// Descriptor for any Syncognix service package, engagement plan, or exclusive offer
/// purchasable through Google Play Billing (In-App Purchase).
class PlayPurchaseItem {
  final String productId;
  final String fallbackTierId;
  final String title;
  final String subtitle;
  final String displayPrice;
  final bool isSubscription;

  const PlayPurchaseItem({
    required this.productId,
    required this.fallbackTierId,
    required this.title,
    required this.subtitle,
    required this.displayPrice,
    this.isSubscription = false,
  });

  /// Builds a Play Console compliant SKU ID (lowercase a-z, 0-9, underscore, max 40 chars).
  static String buildProductId(String prefix, String slug, [String? suffix]) {
    final raw = [prefix, slug, if (suffix != null && suffix.isNotEmpty) suffix]
        .join('_')
        .toLowerCase()
        .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
        .replaceAll(RegExp(r'_+'), '_')
        .replaceAll(RegExp(r'^_|_$'), '');
    return raw.length > 40 ? raw.substring(0, 40) : raw;
  }
}

class PlayBillingState {
  final bool storeAvailable;
  final bool loading;
  final bool purchasePending;
  final String? activeProductId;
  final String? statusMessage;
  final String? errorMessage;
  final Map<String, ProductDetails> products;
  final Set<String> purchasedProductIds;

  const PlayBillingState({
    this.storeAvailable = false,
    this.loading = false,
    this.purchasePending = false,
    this.activeProductId,
    this.statusMessage,
    this.errorMessage,
    this.products = const {},
    this.purchasedProductIds = const {},
  });

  PlayBillingState copyWith({
    bool? storeAvailable,
    bool? loading,
    bool? purchasePending,
    String? activeProductId,
    bool clearActiveProduct = false,
    String? statusMessage,
    bool clearStatus = false,
    String? errorMessage,
    bool clearError = false,
    Map<String, ProductDetails>? products,
    Set<String>? purchasedProductIds,
  }) {
    return PlayBillingState(
      storeAvailable: storeAvailable ?? this.storeAvailable,
      loading: loading ?? this.loading,
      purchasePending: purchasePending ?? this.purchasePending,
      activeProductId:
          clearActiveProduct ? null : (activeProductId ?? this.activeProductId),
      statusMessage:
          clearStatus ? null : (statusMessage ?? this.statusMessage),
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
      products: products ?? this.products,
      purchasedProductIds: purchasedProductIds ?? this.purchasedProductIds,
    );
  }
}

/// Native Google Play Billing (and App Store IAP) service replacing external checkout.
class GooglePlayBillingNotifier extends StateNotifier<PlayBillingState> {
  static const String playSubscriptionsUrl =
      'https://play.google.com/store/account/subscriptions?package=com.syncognix.mobile';

  static const Set<String> _coreProductIds = {
    'syncognix_plan_launch',
    'syncognix_plan_growth',
    'syncognix_plan_continuity',
    'syncognix_consultation_150',
    'syncognix_tier_starter',
    'syncognix_tier_growth',
    'syncognix_tier_scale',
    'syncognix_sub_monthly_core',
  };

  StreamSubscription<List<PurchaseDetails>>? _purchaseSub;
  bool _initialized = false;

  GooglePlayBillingNotifier() : super(const PlayBillingState()) {
    _initialize();
  }

  InAppPurchase? get _iap => kIsWeb ? null : InAppPurchase.instance;

  Future<void> _initialize() async {
    if (_initialized || kIsWeb) return;
    _initialized = true;
    try {
      final iap = _iap;
      if (iap == null) return;
      final available = await iap.isAvailable();
      if (!mounted) return;
      state = state.copyWith(storeAvailable: available);
      if (!available) return;

      _purchaseSub = iap.purchaseStream.listen(
        _onPurchaseUpdates,
        onError: (Object err) {
          if (!mounted) return;
          state = state.copyWith(
            purchasePending: false,
            errorMessage: 'Google Play Billing stream error: $err',
          );
        },
      );

      await queryProducts(_coreProductIds);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[Syncognix PlayBilling] Init skipped/unavailable: $e');
      }
    }
  }

  Future<ProductDetails?> resolveProduct(PlayPurchaseItem item) async {
    final existing = state.products[item.productId] ??
        state.products[item.fallbackTierId];
    if (existing != null) return existing;
    await queryProducts({item.productId, item.fallbackTierId});
    return state.products[item.productId] ??
        state.products[item.fallbackTierId];
  }

  Future<void> queryProducts(Set<String> ids) async {
    final iap = _iap;
    if (iap == null || !state.storeAvailable || ids.isEmpty) return;
    state = state.copyWith(loading: true, clearError: true);
    try {
      final response = await iap.queryProductDetails(ids);
      if (!mounted) return;
      final updated = Map<String, ProductDetails>.from(state.products);
      for (final p in response.productDetails) {
        updated[p.id] = p;
      }
      state = state.copyWith(loading: false, products: updated);
    } catch (e) {
      if (!mounted) return;
      state = state.copyWith(
        loading: false,
        errorMessage: 'Unable to query Google Play products right now.',
      );
    }
  }

  /// Launches the native Google Play Billing purchase flow.
  /// Returns `null` when the Google Play sheet launched cleanly, or an
  /// actionable message if the SKU isn't yet live in Google Play Console.
  Future<String?> purchaseItem(PlayPurchaseItem item) async {
    final iap = _iap;
    if (kIsWeb || iap == null) {
      return 'Google Play Billing is available inside the Android app.';
    }
    if (!state.storeAvailable) {
      final available = await iap.isAvailable();
      if (!mounted) return null;
      state = state.copyWith(storeAvailable: available);
      if (!available) {
        return 'Google Play Store is unavailable on this device. Ensure Google Play is signed in and try again.';
      }
    }

    state = state.copyWith(
      loading: true,
      activeProductId: item.productId,
      clearError: true,
      clearStatus: true,
    );

    final product = await resolveProduct(item);
    if (!mounted) return null;

    if (product == null) {
      state = state.copyWith(
        loading: false,
        clearActiveProduct: true,
      );
      return 'Product "${item.productId}" is ready for Google Play Console activation. Register this SKU (or "${item.fallbackTierId}") in Play Console → Monetize → Products to enable live one-tap Google Play checkout.';
    }

    try {
      final param = PurchaseParam(productDetails: product);
      final started = await iap.buyNonConsumable(purchaseParam: param);
      if (!mounted) return null;
      state = state.copyWith(
        loading: false,
        purchasePending: started,
        statusMessage: started ? 'Opening Google Play checkout...' : null,
      );
      return started ? null : 'Google Play checkout could not be started.';
    } catch (e) {
      if (!mounted) return null;
      final msg = AppServices.friendlyErrorMessage(
        e,
        fallback: 'Unable to open Google Play Billing right now.',
      );
      state = state.copyWith(
        loading: false,
        purchasePending: false,
        clearActiveProduct: true,
        errorMessage: msg,
      );
      return msg;
    }
  }

  Future<String?> restorePurchases() async {
    final iap = _iap;
    if (kIsWeb || iap == null || !state.storeAvailable) {
      return 'Google Play Billing is unavailable on this device.';
    }
    state = state.copyWith(loading: true, clearError: true);
    try {
      await iap.restorePurchases();
      if (!mounted) return null;
      state = state.copyWith(
        loading: false,
        statusMessage: 'Checked Google Play for previous purchases.',
      );
      return null;
    } catch (e) {
      if (!mounted) return null;
      final msg = AppServices.friendlyErrorMessage(
        e,
        fallback: 'Could not restore Google Play purchases.',
      );
      state = state.copyWith(loading: false, errorMessage: msg);
      return msg;
    }
  }

  Future<void> _onPurchaseUpdates(List<PurchaseDetails> purchases) async {
    final iap = _iap;
    for (final purchase in purchases) {
      switch (purchase.status) {
        case PurchaseStatus.pending:
          state = state.copyWith(
            purchasePending: true,
            statusMessage: 'Payment pending confirmation from Google Play...',
          );
          break;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          final updatedIds = Set<String>.from(state.purchasedProductIds)
            ..add(purchase.productID);
          if (purchase.pendingCompletePurchase && iap != null) {
            await iap.completePurchase(purchase);
          }
          await _recordOrderInSupabase(purchase);
          if (!mounted) return;
          state = state.copyWith(
            purchasePending: false,
            loading: false,
            clearActiveProduct: true,
            purchasedProductIds: updatedIds,
            statusMessage: purchase.status == PurchaseStatus.restored
                ? 'Google Play purchase restored (${purchase.productID}).'
                : 'Purchase confirmed via Google Play! Our team has been notified.',
          );
          break;
        case PurchaseStatus.error:
          if (purchase.pendingCompletePurchase && iap != null) {
            await iap.completePurchase(purchase);
          }
          if (!mounted) return;
          state = state.copyWith(
            purchasePending: false,
            loading: false,
            clearActiveProduct: true,
            errorMessage: purchase.error?.message ??
                'Google Play purchase could not be completed.',
          );
          break;
        case PurchaseStatus.canceled:
          if (purchase.pendingCompletePurchase && iap != null) {
            await iap.completePurchase(purchase);
          }
          if (!mounted) return;
          state = state.copyWith(
            purchasePending: false,
            loading: false,
            clearActiveProduct: true,
            statusMessage: 'Google Play checkout was canceled.',
          );
          break;
      }
    }
  }

  Future<void> _recordOrderInSupabase(PurchaseDetails purchase) async {
    final client = AppServices.instance.supabase;
    final uid = client?.auth.currentUser?.id;
    if (client == null || uid == null) return;
    try {
      await client.from('support_tickets').insert({
        'user_id': uid,
        'subject': 'Google Play Order · ${purchase.productID}',
        'message':
            'Confirmed Google Play purchase (Order ID: ${purchase.purchaseID ?? "pending"}, SKU: ${purchase.productID}, Status: ${purchase.status.name}). Ready for kickoff and written scope confirmation.',
        'priority': 'high',
        'status': 'open',
      });
    } catch (_) {
      // Never block purchase completion if optional telemetry log fails.
    }
  }

  @override
  void dispose() {
    _purchaseSub?.cancel();
    super.dispose();
  }
}

final playBillingProvider =
    StateNotifierProvider<GooglePlayBillingNotifier, PlayBillingState>((ref) {
  return GooglePlayBillingNotifier();
});

/// Sleek Liquid-Glass Native Google Play Billing Checkout Sheet.
Future<void> showGooglePlayCheckoutSheet(
  BuildContext context,
  WidgetRef ref,
  PlayPurchaseItem item,
) async {
  // Pre-query live Google Play product price if store is available
  unawaited(ref.read(playBillingProvider.notifier).resolveProduct(item));

  await showModalBottomSheet<void>(
    context: context,
    backgroundColor: Colors.transparent,
    isScrollControlled: true,
    builder: (ctx) => _GooglePlayCheckoutSheet(item: item),
  );
}

class _GooglePlayCheckoutSheet extends ConsumerWidget {
  final PlayPurchaseItem item;
  const _GooglePlayCheckoutSheet({required this.item});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final billing = ref.watch(playBillingProvider);
    final isDark = SyncognixColors.isDark(context);
    final liveProduct = billing.products[item.productId] ??
        billing.products[item.fallbackTierId];
    final priceLabel = liveProduct?.price ?? item.displayPrice;
    final alreadyOwned = billing.purchasedProductIds.contains(item.productId) ||
        billing.purchasedProductIds.contains(item.fallbackTierId);

    return ClipRRect(
      borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 26, sigmaY: 26),
        child: Container(
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF0E1713).withValues(alpha: 0.90)
                : SyncognixColors.white.withValues(alpha: 0.94),
            borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
            border: Border(
              top: BorderSide(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.18)
                    : SyncognixColors.lightBorder,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                22,
                14,
                22,
                MediaQuery.viewInsetsOf(context).bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 38,
                      height: 4,
                      decoration: BoxDecoration(
                        color: SyncognixColors.border(context),
                        borderRadius: BorderRadius.circular(999),
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      const SyncognixMark(size: 40, showContainer: true),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              item.title,
                              style: TextStyle(
                                color: SyncognixColors.textPrimary(context),
                                fontWeight: FontWeight.w700,
                                fontSize: 17,
                              ),
                            ),
                            Text(
                              item.subtitle,
                              style: TextStyle(
                                color: SyncognixColors.textSecondary(context),
                                fontSize: 12.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: SyncognixColors.surfaceSoftBg(context),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: SyncognixColors.brandAccent(context)
                            .withValues(alpha: 0.35),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.shop_rounded,
                          color: SyncognixColors.brandAccent(context),
                          size: 22,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                priceLabel,
                                style: TextStyle(
                                  color: SyncognixColors.textPrimary(context),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 18,
                                ),
                              ),
                              Text(
                                liveProduct != null
                                    ? 'Live Google Play Billing · Instant confirmation'
                                    : 'Google Play Billing · SKU: ${item.productId}',
                                style: TextStyle(
                                  color: SyncognixColors.textSecondary(context),
                                  fontSize: 11.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (alreadyOwned)
                          const SyncognixBadge(label: 'Active'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                  SyncognixPrimaryButton(
                    label: alreadyOwned
                        ? 'Purchased via Google Play'
                        : 'Pay with Google Play',
                    icon: Icons.verified_user_outlined,
                    loading: billing.loading || billing.purchasePending,
                    fullWidth: true,
                    onPressed: alreadyOwned
                        ? null
                        : () async {
                            final msg = await ref
                                .read(playBillingProvider.notifier)
                                .purchaseItem(item);
                            if (!context.mounted) return;
                            if (msg != null) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(
                                  content: Text(msg),
                                  duration: const Duration(seconds: 5),
                                ),
                              );
                            }
                          },
                  ),
                  const SizedBox(height: 10),
                  SyncognixOutlineButton(
                    label: 'Customize Scope via Project Brief',
                    icon: Icons.edit_note_rounded,
                    fullWidth: true,
                    onPressed: () {
                      Navigator.pop(context);
                      context.push('/start');
                    },
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      TextButton(
                        onPressed: () async {
                          final err = await ref
                              .read(playBillingProvider.notifier)
                              .restorePurchases();
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                err ??
                                    'Checked Google Play for previous purchases.',
                              ),
                            ),
                          );
                        },
                        child: Text(
                          'Restore purchases',
                          style: TextStyle(
                            color: SyncognixColors.accentLabel(context),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      TextButton(
                        onPressed: () => AppServices.instance.openExternalUrl(
                          GooglePlayBillingNotifier.playSubscriptionsUrl,
                        ),
                        child: Text(
                          'Play Subscriptions',
                          style: TextStyle(
                            color: SyncognixColors.accentLabel(context),
                            fontSize: 12.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
