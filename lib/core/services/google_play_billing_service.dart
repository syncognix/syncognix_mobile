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
import 'package:in_app_purchase_android/in_app_purchase_android.dart';

/// Descriptor for any Syncognix service package, engagement plan, or exclusive offer
/// purchasable through Google Play Billing (In-App Purchase).
class PlayPurchaseItem {
  final String productId;
  final String title;
  final String subtitle;
  final String displayPrice;
  final String terms;
  final bool isSubscription;

  const PlayPurchaseItem({
    required this.productId,
    required this.title,
    required this.subtitle,
    required this.displayPrice,
    this.terms = '',
    this.isSubscription = false,
  });

  String get billing => !isSubscription
      ? 'one-time'
      : displayPrice.contains('/yr')
          ? 'yearly'
          : 'monthly';
}

bool confirmedPlayOrder(Map<String, dynamic> reply, String sku) =>
    reply['verified'] == true && reply['product_id'] == sku;

bool matchesPlayPlan(ProductDetails product, PlayPurchaseItem item) {
  if (product.id != item.productId || product is! GooglePlayProductDetails) {
    return false;
  }
  final i = product.subscriptionIndex;
  if (!item.isSubscription) return i == null;
  final plans = product.productDetails.subscriptionOfferDetails;
  return i != null &&
      plans != null &&
      i < plans.length &&
      i >= 0 &&
      plans[i].basePlanId == item.billing &&
      plans[i].offerId == null;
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

/// Android only. Google Play receipts are acknowledged on the verified server.
class GooglePlayBillingNotifier extends StateNotifier<PlayBillingState> {
  static const String playSubscriptionsUrl =
      'https://play.google.com/store/account/subscriptions?package=com.syncognix.mobile';

  StreamSubscription<List<PurchaseDetails>>? _purchaseSub;
  late final Future<void> _ready;
  Future<void> _updates = Future.value();
  String? _owner;
  int _revision = 0;
  void _syncOwner() {
    final id = AppServices.instance.api.currentUser?.id;
    if (_owner == id) return;
    _owner = id;
    state = PlayBillingState(storeAvailable: state.storeAvailable);
  }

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
        (batch) {
          _updates = _updates.then((_) => _onPurchaseUpdates(batch));
        },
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
      if (available) {
        await AppServices.instance.initialize();
        if (mounted && AppServices.instance.api.isAuthenticated) {
          _syncOwner();
          await iap.restorePurchases();
        }
      }
    } catch (e) {
      if (kDebugMode) {
        debugPrint('[Syncognix PlayBilling] Store unavailable');
      }
    }
  }

  Future<ProductDetails?> resolveProduct(PlayPurchaseItem item) async {
    await _ready;
    if (!mounted) return null;
    _syncOwner();
    final iap = _iap;
    if (iap == null || state.purchasePending || state.loading) return null;
    final updated = Map<String, ProductDetails>.of(state.products)
      ..remove(item.productId);
    state = state.copyWith(
        loading: true, products: updated, clearError: true, clearStatus: true);
    try {
      if (!await iap.isAvailable()) throw StateError('unavailable');
      final response = await iap.queryProductDetails({item.productId});
      if (!mounted) return null;
      final matches = response.productDetails
          .where((p) => matchesPlayPlan(p, item))
          .toList();
      if (response.error != null || matches.length != 1) {
        throw StateError('unavailable');
      }
      final product = matches.single;
      state = state.copyWith(
          loading: false,
          storeAvailable: true,
          products: {...updated, item.productId: product});
      return product;
    } catch (_) {
      if (mounted) {
        state = state.copyWith(
            loading: false,
            errorMessage:
                'Google Play could not load this package. Check your store account or request a project brief.');
      }
      return null;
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
    _syncOwner();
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

    final product = state.products[item.productId];
    final api = AppServices.instance.api;
    final owner = api.currentUser?.id;
    final revision = _revision;
    try {
      if (product == null ||
          !matchesPlayPlan(product, item) ||
          owner == null ||
          owner != _owner) {
        throw StateError('Refresh checkout');
      }
      final prepared = await api.postJson(
          '/play-orders', {'action': 'prepare', 'product_id': item.productId});
      if (!mounted) return null;
      final account = prepared['account_id'];
      if (prepared['billing'] != item.billing ||
          prepared['product_id'] != item.productId ||
          account is! String ||
          !RegExp(r'^[a-f0-9]{64}$').hasMatch(account) ||
          api.currentUser?.id != owner) {
        throw StateError('Checkout unavailable');
      }
      if (revision != _revision) {
        state = state.copyWith(loading: false, clearActiveProduct: true);
        return 'Purchase history changed. Please review the package again.';
      }
      final param =
          PurchaseParam(productDetails: product, applicationUserName: account);
      final started = await iap.buyNonConsumable(purchaseParam: param);
      if (!mounted || revision != _revision) return null;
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
    await _ready;
    if (!mounted) return null;
    _syncOwner();
    if (!AppServices.instance.api.isAuthenticated) {
      return 'Please sign in to restore purchases.';
    }
    if (state.purchasePending || state.loading) {
      return 'Please finish the current checkout.';
    }
    final iap = _iap;
    if (kIsWeb || iap == null || !state.storeAvailable) {
      return 'Google Play Billing is unavailable on this device.';
    }
    state = state.copyWith(loading: true, clearError: true);
    try {
      state = state.copyWith(purchasedProductIds: const {});
      await iap.restorePurchases();
      await _updates;
      if (!mounted) return null;
      if (state.errorMessage != null) return state.errorMessage;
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
    for (final purchase in purchases) {
      if (!mounted) return;
      _syncOwner();
      if (state.activeProductId == null ||
          state.activeProductId == purchase.productID) {
        _revision++;
      }
      final api = AppServices.instance.api;
      final owner = api.currentUser?.id;
      final sku = purchase.productID;
      final active = state.activeProductId;
      final related = active == null || active == sku;
      void finish({String? error, String? message, bool verified = false}) {
        if (!mounted || api.currentUser?.id != owner) return;
        final owned = Set<String>.of(state.purchasedProductIds);
        if (verified) owned.add(sku);
        state = state.copyWith(
            purchasePending: related ? false : state.purchasePending,
            loading: related ? false : state.loading,
            clearActiveProduct: related,
            purchasedProductIds: owned,
            errorMessage: error,
            clearError: error == null,
            statusMessage: message,
            clearStatus: message == null);
      }

      switch (purchase.status) {
        case PurchaseStatus.pending:
          state = state.copyWith(
              purchasePending: true,
              loading: false,
              activeProductId: sku,
              clearError: true,
              statusMessage:
                  'Waiting for Google Play to confirm payment. No service has been started.');
          break;
        case PurchaseStatus.error:
          finish(
              error:
                  'Google Play could not process this transaction. Check your order history before retrying.');
          break;
        case PurchaseStatus.canceled:
          finish(message: 'Checkout canceled.');
          break;
        case PurchaseStatus.purchased:
        case PurchaseStatus.restored:
          final token = purchase.verificationData.serverVerificationData;
          if (!api.isAuthenticated ||
              token.isEmpty ||
              !sku.startsWith('sx2_')) {
            finish(
                error:
                    'Sign in to the original Syncognix account and restore purchases.');
            break;
          }
          try {
            final result = await api.postJson('/play-orders', {
              'action': 'verify',
              'product_id': sku,
              'purchase_token': token
            });
            if (!confirmedPlayOrder(result, sku)) {
              throw StateError('Verification incomplete');
            }
            finish(
                verified: true,
                message: result['test'] == true
                    ? 'Test purchase verified. No service was ordered.'
                    : result['created'] == true
                        ? 'Order verified. Your kickoff ticket is in Support.'
                        : 'Purchase verified and restored.');
          } catch (_) {
            finish(
                error:
                    'Payment has not been verified. Use Restore purchases with your original account before paying again.');
          }
          break;
      }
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
    final priceLabel = liveProduct == null
        ? 'Store price unavailable'
        : liveProduct.price +
            (item.billing == 'monthly'
                ? ' / month'
                : item.billing == 'yearly'
                    ? ' / year'
                    : '');
    final signedIn = AppServices.instance.api.isAuthenticated;
    final alreadyOwned = signedIn &&
        ref.read(playBillingProvider.notifier)._owner ==
            AppServices.instance.api.currentUser?.id &&
        billing.purchasedProductIds.contains(item.productId);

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
        if (item.terms.isNotEmpty) ...[
          const SizedBox(height: 10),
          Text(item.terms),
        ],
        const SizedBox(height: 6),
        Text(
          'We confirm the scope in writing before work starts.',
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
                              ? 'Renews automatically until canceled. Manage or cancel in Google Play.'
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
        if (liveProduct == null && !billing.loading)
          TextButton(
              onPressed: () =>
                  ref.read(playBillingProvider.notifier).resolveProduct(item),
              child: const Text('Retry Google Play')),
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
                : item.isSubscription
                    ? 'Subscribe with Google Play'
                    : 'Pay with Google Play',
            icon: Icons.verified_user_outlined,
            loading: billing.loading || billing.purchasePending,
            fullWidth: true,
            onPressed: alreadyOwned ||
                    billing.loading ||
                    billing.purchasePending ||
                    liveProduct == null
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
