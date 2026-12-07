import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/services/app_services.dart';
import '../../../core/services/google_play_billing_service.dart';
import '../../../core/theme/syncognix_theme.dart';
import '../../../core/widgets/syncognix_motion.dart';
import '../../../core/widgets/syncognix_widgets.dart';
import '../data/services_repository.dart';
import '../models/service_models.dart';

class ServiceDetailScreen extends ConsumerStatefulWidget {
  final String categorySlug;
  final String serviceSlug;

  const ServiceDetailScreen({
    super.key,
    required this.categorySlug,
    required this.serviceSlug,
  });

  @override
  ConsumerState<ServiceDetailScreen> createState() => _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends ConsumerState<ServiceDetailScreen> {
  @override
  Widget build(BuildContext context) {
    final catalogAsync = ref.watch(servicesCatalogProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Service Details'),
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
      body: catalogAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: SyncognixErrorCard(
              message: 'Could not load service details.',
              onRetry: () => ref.invalidate(servicesCatalogProvider),
            ),
          ),
        ),
        data: (catalog) {
          final service = catalog.serviceBySlug(widget.categorySlug, widget.serviceSlug);
          final category = catalog.categoryBySlug(widget.categorySlug);
          if (service == null) {
            return const Center(child: Text('Service not found'));
          }
          final related = catalog
              .servicesByCategory(widget.categorySlug)
              .where((s) => s.slug != service.slug)
              .take(4)
              .toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: SizedBox(
                  height: 196,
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
                              const Color(0xFF07110D).withValues(alpha: 0.86),
                            ],
                          ),
                        ),
                      ),
                      const Positioned(
                        top: 12,
                        right: 12,
                        child: SyncognixMark(
                          size: 32,
                          showContainer: true,
                          forceWhite: true,
                        ),
                      ),
                      Positioned(
                        left: 16,
                        right: 16,
                        bottom: 14,
                        child: Wrap(
                          spacing: 8,
                          runSpacing: 6,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xFF07110D)
                                    .withValues(alpha: 0.80),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: SyncognixColors.primaryGreen
                                      .withValues(alpha: 0.45),
                                ),
                              ),
                              child: Text(
                                'Services · ${category?.shortTitle ?? widget.categorySlug}',
                                style: const TextStyle(
                                  color: SyncognixColors.accentText,
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                service.title,
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontSize: 27),
              ),
              const SizedBox(height: 10),
              Text(
                service.description,
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: SyncognixColors.textSecondary(context),
                      fontSize: 15,
                    ),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  SyncognixBadge(label: service.formattedStartingPrice, icon: Icons.sell_outlined),
                  const SyncognixBadge(label: 'Outcome-led scope', icon: Icons.verified_outlined),
                ],
              ),
              if (service.problem.isNotEmpty) ...[
                const SizedBox(height: 24),
                const SectionHeader(
                  eyebrow: 'The problem it solves',
                  title: 'Why this matters',
                ),
                const SizedBox(height: 10),
                SyncognixCard(
                  child: Text(
                    service.problem,
                    style: TextStyle(
                      color: SyncognixColors.textPrimary(context),
                      fontSize: 14,
                      height: 1.55,
                    ),
                  ),
                ),
              ],
              if (service.deliverables.isNotEmpty) ...[
                const SizedBox(height: 24),
                const SectionHeader(
                  eyebrow: 'Concrete scope',
                  title: 'What the engagement includes',
                ),
                const SizedBox(height: 12),
                SyncognixCard(
                  child: Column(
                    children: service.deliverables
                        .map(
                          (d) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(Icons.check_circle_rounded,
                                    size: 18, color: SyncognixColors.brandAccent(context)),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text(
                                    d,
                                    style: TextStyle(
                                      color: SyncognixColors.textPrimary(context),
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
              if (service.packages.isNotEmpty) ...[
                const SizedBox(height: 28),
                const SectionHeader(
                  eyebrow: 'Transparent pricing',
                  title: 'Pick the package that fits.',
                ),
                const SizedBox(height: 14),
                ...service.packages.map((pkg) => _buildPackageCard(context, service, pkg)),
              ],
              const SizedBox(height: 20),
              SyncognixCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Not sure which package fits?',
                      style: TextStyle(
                        color: SyncognixColors.textPrimary(context),
                        fontWeight: FontWeight.w700,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Send a guided project brief and our senior team will recommend the right package or strategy session.',
                      style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 13.5),
                    ),
                    const SizedBox(height: 14),
                    SyncognixOutlineButton(
                      label: 'Start a Project Brief',
                      icon: Icons.edit_note_rounded,
                      fullWidth: true,
                      onPressed: () => context.push('/start'),
                    ),
                  ],
                ),
              ),
              if (service.faqs.isNotEmpty) ...[
                const SizedBox(height: 28),
                const SectionHeader(
                  eyebrow: 'Good questions',
                  title: 'Frequently asked questions',
                ),
                const SizedBox(height: 12),
                ...service.faqs.map(
                  (f) => Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SyncognixCard(
                      padding: EdgeInsets.zero,
                      child: ExpansionTile(
                        iconColor: SyncognixColors.brandAccent(context),
                        collapsedIconColor: SyncognixColors.textSecondary(context),
                        title: Text(
                          f.question,
                          style: TextStyle(
                            color: SyncognixColors.textPrimary(context),
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 14),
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
              if (related.isNotEmpty) ...[
                const SizedBox(height: 28),
                SectionHeader(
                  eyebrow: 'Related services',
                  title: 'More in ${category?.shortTitle ?? 'this discipline'}',
                ),
                const SizedBox(height: 12),
                ...related.map(
                  (r) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: SyncognixCard(
                      onTap: () => context.push('/services/${r.categorySlug}/${r.slug}'),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.title,
                                  style: TextStyle(
                                    color: SyncognixColors.textPrimary(context),
                                    fontWeight: FontWeight.w600,
                                    fontSize: 14.5,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  r.formattedStartingPrice,
                                  style: TextStyle(
                                    color: SyncognixColors.accentLabel(context),
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Icon(Icons.chevron_right_rounded,
                              color: SyncognixColors.brandAccent(context)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildPackageCard(
    BuildContext context,
    ServiceItem service,
    ServicePackage pkg,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: SyncognixCard(
        highlighted: pkg.popular,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    pkg.name,
                    style: TextStyle(
                      color: SyncognixColors.textPrimary(context),
                      fontWeight: FontWeight.w700,
                      fontSize: 18,
                    ),
                  ),
                ),
                if (pkg.popular) const SyncognixBadge(label: 'Most popular'),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'USD ${pkg.formattedPrice}',
              style: TextStyle(
                color: SyncognixColors.brandAccent(context),
                fontWeight: FontWeight.w800,
                fontSize: 22,
              ),
            ),
            if (pkg.description.isNotEmpty) ...[
              const SizedBox(height: 6),
              Text(
                pkg.description,
                style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 13.5),
              ),
            ],
            if (pkg.features.isNotEmpty) ...[
              const SizedBox(height: 14),
              ...pkg.features.take(10).map(
                    (f) => Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Icon(Icons.check_rounded,
                              size: 16, color: SyncognixColors.brandAccent(context)),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              f,
                              style: TextStyle(
                                color: SyncognixColors.textPrimary(context),
                                fontSize: 13,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
            ],
            const SizedBox(height: 14),
            SyncognixPrimaryButton(
              label: 'Purchase via Google Play — ${pkg.formattedPrice}',
              icon: Icons.shop_rounded,
              fullWidth: true,
              onPressed: () => _openCheckoutSheet(context, service, pkg),
            ),
            const SizedBox(height: 8),
            Text(
              'Secure in-app billing powered by Google Play. Scope confirmed in writing at kickoff.',
              style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 11.5),
            ),
          ],
        ),
      ),
    );
  }

  void _openCheckoutSheet(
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
