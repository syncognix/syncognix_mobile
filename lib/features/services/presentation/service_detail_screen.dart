import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/app_services.dart';
import '../../../core/services/google_play_billing_service.dart';
import '../../../core/theme/syncognix_theme.dart';
import '../../../core/widgets/syncognix_motion.dart';
import '../../../core/widgets/syncognix_widgets.dart';
import '../data/services_repository.dart';
import '../models/service_models.dart';

/// Fiverr Pro + Contra + Upwork inspired Service Detail Page:
/// - Full-bleed visual hero banner with Pro Verified studio signal
/// - Interactive Segmented Tier Tabs (Starter / Growth / Scale) with popular tier pre-selected
/// - Scannable feature checklist with collapsible overflow drawer
/// - Persistent Liquid-Glass Sticky Bottom CTA Bar synced live to the selected tier
/// - Horizontal Contra-style visual Related Services carousel
class ServiceDetailScreen extends ConsumerStatefulWidget {
  final String categorySlug;
  final String serviceSlug;

  const ServiceDetailScreen({
    super.key,
    required this.categorySlug,
    required this.serviceSlug,
  });

  @override
  ConsumerState<ServiceDetailScreen> createState() =>
      _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends ConsumerState<ServiceDetailScreen> {
  int? _selectedTierIndex;
  bool _showAllFeatures = false;

  int _resolveTierIndex(List<ServicePackage> packages) {
    if (packages.isEmpty) return 0;
    if (_selectedTierIndex != null &&
        _selectedTierIndex! >= 0 &&
        _selectedTierIndex! < packages.length) {
      return _selectedTierIndex!;
    }
    final popularIdx = packages.indexWhere((p) => p.popular);
    return popularIdx >= 0 ? popularIdx : 0;
  }

  @override
  Widget build(BuildContext context) {
    final catalogAsync = ref.watch(servicesCatalogProvider);

    return catalogAsync.when(
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Service Details')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (_, __) => Scaffold(
        appBar: AppBar(title: const Text('Service Details')),
        body: Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: SyncognixErrorCard(
              message: 'Could not load service details.',
              onRetry: () => ref.invalidate(servicesCatalogProvider),
            ),
          ),
        ),
      ),
      data: (catalog) {
        final service =
            catalog.serviceBySlug(widget.categorySlug, widget.serviceSlug);
        final category = catalog.categoryBySlug(widget.categorySlug);
        if (service == null) {
          return Scaffold(
            appBar: AppBar(title: const Text('Service Details')),
            body: const Center(child: Text('Service not found')),
          );
        }

        final packages = service.packages;
        final activeIdx = _resolveTierIndex(packages);
        final activePkg = packages.isNotEmpty ? packages[activeIdx] : null;
        final related = catalog
            .servicesByCategory(widget.categorySlug)
            .where((s) => s.slug != service.slug)
            .take(6)
            .toList();

        return Scaffold(
          extendBody: true,
          appBar: AppBar(
            title: Text(
              category?.shortTitle ?? 'Service Details',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.open_in_new_rounded, size: 20),
                tooltip: 'Open on syncognix.com',
                onPressed: () => AppServices.instance.openExternalUrl(
                  'https://syncognix.com/services/${widget.categorySlug}/${widget.serviceSlug}',
                ),
              ),
            ],
          ),
          bottomNavigationBar: activePkg != null
              ? _StickyPlayCheckoutBar(
                  package: activePkg,
                  onInquire: () => context.push('/start'),
                  onContinue: () =>
                      _openPlayCheckout(context, service, activePkg),
                )
              : null,
          body: ResponsiveContent(
            maxWidth: 880,
            child: ListView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 130),
              children: [
                // 1. Full-bleed Visual Hero Card (Contra / Fiverr Pro style)
                ClipRRect(
                  borderRadius: BorderRadius.circular(24),
                  child: SizedBox(
                    height: 214,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        SyncognixEditorialImage(
                          networkUrl: service.imageUrl,
                          fallbackAsset: categoryAssetPath(service.categorySlug),
                          fit: BoxFit.cover,
                        ),
                        DecoratedBox(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.black.withValues(alpha: 0.14),
                                const Color(0xFF07110D).withValues(alpha: 0.88),
                              ],
                            ),
                          ),
                        ),
                        // Top-left Syncognix Pro Verified pill + Top-right S-Mark
                        Positioned(
                          top: 14,
                          left: 14,
                          right: 14,
                          child: Row(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF07110D)
                                      .withValues(alpha: 0.78),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: SyncognixColors.primaryGreen
                                        .withValues(alpha: 0.55),
                                  ),
                                ),
                                child: const Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.verified_rounded,
                                      size: 13,
                                      color: SyncognixColors.mint,
                                    ),
                                    SizedBox(width: 5),
                                    Text(
                                      'Syncognix Pro',
                                      style: TextStyle(
                                        color: SyncognixColors.white,
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const Spacer(),
                              const SyncognixMark(
                                size: 34,
                                showContainer: true,
                                forceWhite: true,
                              ),
                            ],
                          ),
                        ),
                        Positioned(
                          left: 16,
                          right: 16,
                          bottom: 14,
                          child: Text(
                            service.title,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: SyncognixColors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.4,
                              height: 1.15,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),

                // 2. Marketplace Trust Signal Strip (Upwork / Fiverr / Guru SafePay)
                const Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    SyncognixBadge(
                      label: 'Written Scope',
                      icon: Icons.description_outlined,
                    ),
                    SyncognixBadge(
                      label: 'Fixed Pricing',
                      icon: Icons.sell_outlined,
                    ),
                    SyncognixBadge(
                      label: 'Google Play Protected',
                      icon: Icons.shield_outlined,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  service.description,
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: SyncognixColors.textSecondary(context),
                        fontSize: 14.5,
                        height: 1.55,
                      ),
                ),

                // 3. FIVERR-STYLE INTERACTIVE SEGMENTED TIER TABS
                if (packages.isNotEmpty && activePkg != null) ...[
                  const SizedBox(height: 22),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Select Package',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context)
                              .textTheme
                              .titleLarge
                              ?.copyWith(fontSize: 19),
                        ),
                      ),
                      const SizedBox(width: 8),
                      if (activePkg.popular)
                        const SyncognixBadge(
                          label: 'Most Popular',
                          icon: Icons.auto_awesome_rounded,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  // Segmented Tier Selector Bar
                  Container(
                    padding: const EdgeInsets.all(4),
                    decoration: BoxDecoration(
                      color: SyncognixColors.surfaceSoftBg(context),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                        color: SyncognixColors.border(context),
                      ),
                    ),
                    child: Row(
                      children: List.generate(packages.length, (i) {
                        final pkg = packages[i];
                        final selected = i == activeIdx;
                        final isDark = SyncognixColors.isDark(context);
                        return Expanded(
                          child: GestureDetector(
                            onTap: () {
                              HapticFeedback.selectionClick();
                              setState(() {
                                _selectedTierIndex = i;
                                _showAllFeatures = false;
                              });
                            },
                            child: AnimatedContainer(
                              duration: const Duration(milliseconds: 240),
                              curve: const Cubic(0.22, 1.0, 0.36, 1.0),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 10,
                              ),
                              decoration: BoxDecoration(
                                color: selected
                                    ? (isDark
                                        ? SyncognixColors.surfaceElevated
                                        : SyncognixColors.white)
                                    : Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                                border: selected
                                    ? Border.all(
                                        color: SyncognixColors.brandAccent(
                                                context)
                                            .withValues(alpha: 0.55),
                                        width: 1.2,
                                      )
                                    : null,
                                boxShadow: selected
                                    ? [
                                        BoxShadow(
                                          color: Colors.black.withValues(
                                            alpha: isDark ? 0.28 : 0.06,
                                          ),
                                          blurRadius: 8,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    pkg.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: selected
                                          ? SyncognixColors.textPrimary(context)
                                          : SyncognixColors.textSecondary(
                                              context),
                                      fontWeight: selected
                                          ? FontWeight.w700
                                          : FontWeight.w500,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    pkg.price > 0
                                        ? '\$${pkg.price}'
                                        : 'Custom',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: selected
                                          ? SyncognixColors.brandAccent(context)
                                          : SyncognixColors.textSecondary(
                                              context),
                                      fontWeight: FontWeight.w800,
                                      fontSize: 13.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        );
                      }),
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Animated Active Tier Details Card
                  AnimatedSwitcher(
                    duration: const Duration(milliseconds: 260),
                    switchInCurve: Curves.easeOutCubic,
                    child: SyncognixCard(
                      key: ValueKey('${activeIdx}_${activePkg.name}'),
                      highlighted: activePkg.popular,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Flexible(
                                child: Text(
                                  activePkg.formattedPrice,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: SyncognixColors.brandAccent(context),
                                    fontWeight: FontWeight.w800,
                                    fontSize: 24,
                                    letterSpacing: -0.5,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Flexible(
                                child: Text(
                                  activePkg.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  textAlign: TextAlign.end,
                                  style: TextStyle(
                                    color: SyncognixColors.textPrimary(context),
                                    fontWeight: FontWeight.w700,
                                    fontSize: 15,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (activePkg.description.isNotEmpty) ...[
                            const SizedBox(height: 8),
                            Text(
                              activePkg.description,
                              style: TextStyle(
                                color: SyncognixColors.textSecondary(context),
                                fontSize: 13.5,
                                height: 1.45,
                              ),
                            ),
                          ],
                          if (activePkg.features.isNotEmpty) ...[
                            const SizedBox(height: 14),
                            const Divider(height: 1),
                            const SizedBox(height: 12),
                            ...(_showAllFeatures
                                    ? activePkg.features
                                    : activePkg.features.take(5))
                                .map(
                              (f) => Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Icon(
                                      Icons.check_circle_rounded,
                                      size: 17,
                                      color:
                                          SyncognixColors.brandAccent(context),
                                    ),
                                    const SizedBox(width: 9),
                                    Expanded(
                                      child: Text(
                                        f,
                                        style: TextStyle(
                                          color: SyncognixColors.textPrimary(
                                              context),
                                          fontSize: 13.5,
                                          height: 1.35,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            if (activePkg.features.length > 5)
                              TextButton.icon(
                                style: TextButton.styleFrom(
                                  padding: EdgeInsets.zero,
                                  visualDensity: VisualDensity.compact,
                                ),
                                onPressed: () => setState(
                                  () => _showAllFeatures = !_showAllFeatures,
                                ),
                                icon: Icon(
                                  _showAllFeatures
                                      ? Icons.expand_less_rounded
                                      : Icons.expand_more_rounded,
                                  size: 18,
                                  color: SyncognixColors.brandAccent(context),
                                ),
                                label: Text(
                                  _showAllFeatures
                                      ? 'Show less'
                                      : 'Show all deliverables',
                                  style: TextStyle(
                                    color: SyncognixColors.brandAccent(context),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],

                // 4. Collapsible Scope & Problem Details (clean, scannable)
                if (service.deliverables.isNotEmpty) ...[
                  const SizedBox(height: 22),
                  SyncognixCard(
                    padding: EdgeInsets.zero,
                    child: ExpansionTile(
                      initiallyExpanded: true,
                      iconColor: SyncognixColors.brandAccent(context),
                      collapsedIconColor:
                          SyncognixColors.textSecondary(context),
                      title: Text(
                        'What’s included in this engagement',
                        style: TextStyle(
                          color: SyncognixColors.textPrimary(context),
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      childrenPadding:
                          const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: service.deliverables
                          .map(
                            (d) => Padding(
                              padding: const EdgeInsets.only(bottom: 8),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Icon(
                                    Icons.check_rounded,
                                    size: 17,
                                    color: SyncognixColors.brandAccent(context),
                                  ),
                                  const SizedBox(width: 9),
                                  Expanded(
                                    child: Text(
                                      d,
                                      style: TextStyle(
                                        color: SyncognixColors.textPrimary(
                                            context),
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ],

                if (service.problem.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  SyncognixCard(
                    padding: EdgeInsets.zero,
                    child: ExpansionTile(
                      iconColor: SyncognixColors.brandAccent(context),
                      collapsedIconColor:
                          SyncognixColors.textSecondary(context),
                      title: Text(
                        'Why this matters',
                        style: TextStyle(
                          color: SyncognixColors.textPrimary(context),
                          fontWeight: FontWeight.w700,
                          fontSize: 15,
                        ),
                      ),
                      childrenPadding:
                          const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      children: [
                        Text(
                          service.problem,
                          style: TextStyle(
                            color: SyncognixColors.textSecondary(context),
                            fontSize: 13.5,
                            height: 1.55,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                // 5. FAQs
                if (service.faqs.isNotEmpty) ...[
                  const SizedBox(height: 24),
                  Text(
                    'Frequently Asked',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontSize: 19),
                  ),
                  const SizedBox(height: 10),
                  ...service.faqs.map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: SyncognixCard(
                        padding: EdgeInsets.zero,
                        child: ExpansionTile(
                          iconColor: SyncognixColors.brandAccent(context),
                          collapsedIconColor:
                              SyncognixColors.textSecondary(context),
                          title: Text(
                            f.question,
                            style: TextStyle(
                              color: SyncognixColors.textPrimary(context),
                              fontWeight: FontWeight.w600,
                              fontSize: 14,
                            ),
                          ),
                          childrenPadding:
                              const EdgeInsets.fromLTRB(16, 0, 16, 14),
                          children: [
                            Text(
                              f.answer,
                              style: TextStyle(
                                color: SyncognixColors.textSecondary(context),
                                fontSize: 13.5,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],

                // 6. Contra / Fiverr Visual Horizontal Related Services Carousel
                if (related.isNotEmpty) ...[
                  const SizedBox(height: 26),
                  Text(
                    'More in ${category?.shortTitle ?? 'this discipline'}',
                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(fontSize: 19),
                  ),
                  const SizedBox(height: 12),
                  SizedBox(
                    height: 206,
                    child: ListView.separated(
                      scrollDirection: Axis.horizontal,
                      itemCount: related.length,
                      separatorBuilder: (_, __) => const SizedBox(width: 12),
                      itemBuilder: (context, i) {
                        final r = related[i];
                        return SizedBox(
                          width: 224,
                          child: SpringTapScale(
                            onTap: () => context
                                .push('/services/${r.categorySlug}/${r.slug}'),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(18),
                              child: Container(
                                decoration: BoxDecoration(
                                  color: SyncognixColors.cardBg(context),
                                  borderRadius: BorderRadius.circular(18),
                                  border: Border.all(
                                    color: SyncognixColors.border(context),
                                  ),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    SizedBox(
                                      height: 102,
                                      width: double.infinity,
                                      child: SyncognixEditorialImage(
                                        networkUrl: r.imageUrl,
                                        fallbackAsset:
                                            categoryAssetPath(r.categorySlug),
                                        fit: BoxFit.cover,
                                      ),
                                    ),
                                    Padding(
                                      padding: const EdgeInsets.all(11),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            r.title,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              color:
                                                  SyncognixColors.textPrimary(
                                                      context),
                                              fontWeight: FontWeight.w700,
                                              fontSize: 13.5,
                                            ),
                                          ),
                                          const SizedBox(height: 4),
                                          Text(
                                            r.formattedStartingPrice,
                                            style: TextStyle(
                                              color:
                                                  SyncognixColors.brandAccent(
                                                      context),
                                              fontWeight: FontWeight.w700,
                                              fontSize: 12.5,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  void _openPlayCheckout(
    BuildContext context,
    ServiceItem service,
    ServicePackage pkg,
  ) {
    final isSub = pkg.billing.contains('/mo') || pkg.billing.contains('month');
    final tierFallback = pkg.popular
        ? 'syncognix_tier_growth'
        : (pkg.price >= 2500 ? 'syncognix_tier_scale' : 'syncognix_tier_starter');
    showGooglePlayCheckoutSheet(
      context,
      ref,
      PlayPurchaseItem(
        productId: PlayPurchaseItem.buildProductId(
          'syncognix_svc',
          service.slug,
          pkg.name,
        ),
        fallbackTierId: isSub ? 'syncognix_sub_monthly_core' : tierFallback,
        title: '${service.title} · ${pkg.name}',
        subtitle: 'Google Play In-App Purchase',
        displayPrice: 'USD ${pkg.formattedPrice}',
        isSubscription: isSub,
      ),
    );
  }
}

/// Fiverr Mobile Signature Persistent Liquid-Glass Sticky Bottom CTA Bar
/// Syncs live with whichever tier tab is selected above.
class _StickyPlayCheckoutBar extends StatelessWidget {
  final ServicePackage package;
  final VoidCallback onInquire;
  final VoidCallback onContinue;

  const _StickyPlayCheckoutBar({
    required this.package,
    required this.onInquire,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = SyncognixColors.isDark(context);

    return ClipRect(
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
        child: Container(
          decoration: BoxDecoration(
            color: isDark
                ? const Color(0xFF0C1511).withValues(alpha: 0.86)
                : SyncognixColors.white.withValues(alpha: 0.90),
            border: Border(
              top: BorderSide(
                color: isDark
                    ? Colors.white.withValues(alpha: 0.14)
                    : SyncognixColors.lightBorder,
              ),
            ),
          ),
          child: SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          package.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: SyncognixColors.textSecondary(context),
                            fontSize: 11.5,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            package.formattedPrice,
                            maxLines: 1,
                            style: TextStyle(
                              color: SyncognixColors.textPrimary(context),
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.outlined(
                    tooltip: 'Custom Brief',
                    onPressed: onInquire,
                    style: IconButton.styleFrom(
                      side: BorderSide(color: SyncognixColors.border(context)),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      minimumSize: const Size(44, 44),
                    ),
                    icon: Icon(
                      Icons.chat_bubble_outline_rounded,
                      size: 19,
                      color: SyncognixColors.textPrimary(context),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    flex: 6,
                    child: SyncognixPrimaryButton(
                      label: 'Continue',
                      icon: Icons.shop_rounded,
                      fullWidth: true,
                      onPressed: onContinue,
                    ),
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
