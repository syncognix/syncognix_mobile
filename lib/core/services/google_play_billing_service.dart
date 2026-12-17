import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import '../theme/syncognix_theme.dart';
import '../widgets/right_side_drawer.dart';
import '../widgets/syncognix_widgets.dart';
import 'app_services.dart';

/// Descriptor for any Syncognix service package, engagement plan, or exclusive offer
/// purchasable through Google Play Billing (In-App Purchase).
class PlayPurchaseItem {
  final String productId;
  final String title;
  final String subtitle;
  final String displayPrice;
  final bool isSubscription;

  const PlayPurchaseItem({
    required this.productId,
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
      statusMessage: clearStatus ? null : (statusMessage ?? this.statusMessage),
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

  StreamSubscription<List<PurchaseDetails>>? _purchaseSub;
  late final Future<void> _ready;

  GooglePlayBillingNotifier() : super(const PlayBillingState()) {
    _ready = _initialize();
  }

  InAppPurchase? get _iap =>
      kIsWeb || defaultTargetPlatform != TargetPlatform.android
          ? null
          : InAppPurchase.instance;

  Future<void> _initialize() async {
    if (kIsWeb) return;
    try {
      final iap = _iap;
      if (iap == null) return;
      _purchaseSub = iap.purchaseStream.listen(
        _onPurchaseUpdates,
        onError: (Object err) {
          if (!mounted) return;
          state = state.copyWith(
            purchasePending: false,
            errorMessage:
                'Google Play stopped responding. Check your purchases and try again.',
          );
        },
      );

      final available = await iap.isAvailable();
      if (!mounted) return;
      state = state.copyWith(storeAvailable: available);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[Syncognix PlayBilling] Init skipped/unavailable: $e');
      }
    }
  }

  Future<ProductDetails?> resolveProduct(PlayPurchaseItem item) async {
    if (!state.storeAvailable) await _ready;
    if (!mounted) return null;
    final existing = state.products[item.productId];
    if (existing != null) return existing;
    await queryProducts({item.productId});
    if (!mounted) return null;
    return state.products[item.productId];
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
    if (state.purchasePending || state.loading) {
      return 'Please wait for the current checkout.';
    }
    if (!AppServices.instance.api.isAuthenticated) {
      return 'Please sign in before checkout.';
    }
    if (!state.storeAvailable) {
      return 'Google Play is unavailable. Sign in to the Play Store and try again.';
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
      return 'This package is unavailable in Google Play. Request a project brief instead.';
    }

    try {
      final param = PurchaseParam(productDetails: product);
      final started = await iap.buyNonConsumable(purchaseParam: param);
      if (!mounted) return null;
      state = state.copyWith(
        loading: false,
        purchasePending: started,
        clearActiveProduct: !started,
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
      if (!mounted) return;
      try {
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
            final recorded = await _recordOrderInBackend(purchase);
            if (!mounted) return;
            state = state.copyWith(
              purchasePending: false,
              loading: false,
              clearActiveProduct: true,
              purchasedProductIds: updatedIds,
              clearError: true,
              statusMessage: !recorded
                  ? 'Google Play confirmed this purchase. Sign in and restore purchases to sync it with your account.'
                  : purchase.status == PurchaseStatus.restored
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
      } catch (_) {
        if (!mounted) return;
        state = state.copyWith(
            loading: false,
            purchasePending: false,
            clearStatus: true,
            clearActiveProduct: true,
            errorMessage:
                'Google Play could not finish processing. Check your purchases and try restoring them.');
      }
    }
  }

  Future<bool> _recordOrderInBackend(PurchaseDetails purchase) async {
    final api = AppServices.instance.api;
    if (!api.isAuthenticated || purchase.purchaseID == null) return false;
    try {
      await api.postJson('/play-orders', {
        'product_id': purchase.productID,
        'purchase_id': purchase.purchaseID ?? 'pending',
        'status': purchase.status.name,
        'platform': kIsWeb ? 'web' : defaultTargetPlatform.name,
      });
      return true;
    } catch (_) {
      return false;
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

/// Sleek Right-Side Liquid-Glass Native Google Play Billing Checkout Drawer.
Future<void> showGooglePlayCheckoutSheet(
  BuildContext context,
  WidgetRef ref,
  PlayPurchaseItem item,
) async {
  // Pre-query live Google Play product price if store is available
  unawaited(ref.read(playBillingProvider.notifier).resolveProduct(item));

  await showRightSideDrawer<void>(
    context: context,
    title: 'Google Play Checkout',
    subtitle: item.subtitle,
    leading: const SyncognixMark(size: 32, showContainer: true),
    builder: (ctx) => _GooglePlayCheckoutDrawerBody(
      parentContext: context,
      drawerContext: ctx,
      item: item,
    ),
  );
}

class _GooglePlayCheckoutDrawerBody extends ConsumerWidget {
  final BuildContext parentContext;
  final BuildContext drawerContext;
  final PlayPurchaseItem item;
  const _GooglePlayCheckoutDrawerBody({
    required this.parentContext,
    required this.drawerContext,
    required this.item,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final billing = ref.watch(playBillingProvider);
    final liveProduct = billing.products[item.productId];
    final priceLabel = liveProduct?.price ?? item.displayPrice;
    final signedIn = AppServices.instance.api.isAuthenticated;
    final alreadyOwned = billing.purchasedProductIds.contains(item.productId);

    return ListView(
      padding: EdgeInsets.fromLTRB(
        20,
        18,
        20,
        MediaQuery.viewInsetsOf(context).bottom + 24,
      ),
      children: [
        Text(
          item.title,
          style: TextStyle(
            color: SyncognixColors.textPrimary(context),
            fontWeight: FontWeight.w800,
            fontSize: 19,
            letterSpacing: -0.3,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          'Protected by native Google Play Billing with written scope confirmation before production starts.',
          style: TextStyle(
            color: SyncognixColors.textSecondary(context),
            fontSize: 13,
            height: 1.45,
          ),
        ),
        const SizedBox(height: 18),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: SyncognixColors.surfaceSoftBg(context),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color:
                  SyncognixColors.brandAccent(context).withValues(alpha: 0.38),
            ),
          ),
          child: Row(
            children: [
              Icon(
                Icons.shop_rounded,
                color: SyncognixColors.brandAccent(context),
                size: 24,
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
                    const SizedBox(height: 2),
                    Text(
                      liveProduct != null
                          ? item.isSubscription
                              ? 'Subscription · Check renewal terms in Google Play'
                              : 'One-time purchase through Google Play'
                          : billing.loading
                              ? 'Checking availability…'
                              : 'Currently unavailable on Google Play',
                      style: TextStyle(
                        color: SyncognixColors.textSecondary(context),
                        fontSize: 11.5,
                      ),
                    ),
                  ],
                ),
              ),
              if (alreadyOwned) const SyncognixBadge(label: 'Active'),
            ],
          ),
        ),
        const SizedBox(height: 18),
        const Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            SyncognixBadge(
              label: 'Written Scope',
              icon: Icons.description_outlined,
            ),
            SyncognixBadge(
              label: 'Play Protected',
              icon: Icons.verified_user_outlined,
            ),
          ],
        ),
        const SizedBox(height: 22),
        if (billing.errorMessage != null || billing.statusMessage != null)
          Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Semantics(
                  liveRegion: true,
                  child: Text(billing.errorMessage ?? billing.statusMessage!))),
        if (!signedIn)
          SyncognixPrimaryButton(
              label: 'Sign in to purchase',
              fullWidth: true,
              onPressed: () {
                Navigator.pop(drawerContext);
                if (parentContext.mounted) parentContext.push('/auth/login');
              })
        else
          SyncognixPrimaryButton(
            label: alreadyOwned
                ? 'Purchased via Google Play'
                : 'Pay with Google Play',
            icon: Icons.verified_user_outlined,
            loading: billing.loading || billing.purchasePending,
            fullWidth: true,
            onPressed: alreadyOwned || liveProduct == null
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
            Navigator.pop(drawerContext);
            if (parentContext.mounted) {
              parentContext.push('/start');
            }
          },
        ),
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.spaceBetween,
          spacing: 8,
          runSpacing: 4,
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
                      err ?? 'Checked Google Play for previous purchases.',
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
    );
  }
}
