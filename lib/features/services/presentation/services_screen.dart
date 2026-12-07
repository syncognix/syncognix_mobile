import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/syncognix_theme.dart';
import '../../../core/widgets/right_side_drawer.dart';
import '../../../core/widgets/syncognix_motion.dart';
import '../../../core/widgets/syncognix_widgets.dart';
import '../data/services_repository.dart';
import '../models/service_models.dart';

enum _BudgetFilter { all, under1k, mid1kTo3k, over3k }

/// Fiverr + Upwork + Contra inspired Services Marketplace Screen.
/// Features conversational search, contextual budget filter sheet,
/// portfolio-forward Popular Gig cards, visual category cards, and zero clutter.
class ServicesScreen extends ConsumerStatefulWidget {
  const ServicesScreen({super.key});

  @override
  ConsumerState<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends ConsumerState<ServicesScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String? _selectedCategory;
  _BudgetFilter _budget = _BudgetFilter.all;

  static const _quickTags = [
    'Shopify',
    'AI Agent',
    'Mobile App',
    'SEO',
    'Branding',
    'AWS',
  ];

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _matchesBudget(ServiceItem s) {
    return switch (_budget) {
      _BudgetFilter.all => true,
      _BudgetFilter.under1k => s.startingPrice > 0 && s.startingPrice < 1000,
      _BudgetFilter.mid1kTo3k =>
        s.startingPrice >= 1000 && s.startingPrice <= 3000,
      _BudgetFilter.over3k => s.startingPrice > 3000,
    };
  }

  String get _budgetLabel => switch (_budget) {
        _BudgetFilter.all => 'Budget',
        _BudgetFilter.under1k => 'Under \$1k',
        _BudgetFilter.mid1kTo3k => '\$1k–\$3k',
        _BudgetFilter.over3k => '\$3k+',
      };

  @override
  Widget build(BuildContext context) {
    final catalogAsync = ref.watch(servicesCatalogProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Explore Services'),
        actions: [
          TextButton(
            onPressed: () => context.push('/start'),
            child: Text(
              'Start Brief',
              style: TextStyle(
                color: SyncognixColors.brandAccent(context),
                fontWeight: FontWeight.w700,
              ),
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
              message: 'Could not load Syncognix services.',
              onRetry: () => ref.invalidate(servicesCatalogProvider),
            ),
          ),
        ),
        data: (catalog) {
          final isFiltering = _query.trim().isNotEmpty ||
              _selectedCategory != null ||
              _budget != _BudgetFilter.all;

          final filtered = catalog.services.where((s) {
            final matchesCat =
                _selectedCategory == null || s.categorySlug == _selectedCategory;
            if (!matchesCat || !_matchesBudget(s)) return false;
            if (_query.trim().isEmpty) return true;
            final q = _query.toLowerCase();
            return s.title.toLowerCase().contains(q) ||
                s.description.toLowerCase().contains(q) ||
                s.categorySlug.toLowerCase().contains(q);
          }).toList();

          // Curated flagship gigs across disciplines for Fiverr/Contra "Popular" row
          final popularGigs = <ServiceItem>[];
          final seenCats = <String>{};
          for (final s in catalog.services) {
            if (seenCats.add(s.categorySlug)) {
              popularGigs.add(s);
              if (popularGigs.length >= 8) break;
            }
          }

          return CustomScrollView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              // 1. Upwork / Fiverr Conversational Search Bar + Contextual Budget Filter
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _searchCtrl,
                              onChanged: (v) => setState(() => _query = v),
                              decoration: InputDecoration(
                                hintText: 'What do you want built?',
                                prefixIcon: Icon(
                                  Icons.search_rounded,
                                  color: SyncognixColors.textSecondary(context),
                                ),
                                suffixIcon: _query.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.clear_rounded),
                                        onPressed: () {
                                          _searchCtrl.clear();
                                          setState(() => _query = '');
                                        },
                                      )
                                    : null,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          SpringTapScale(
                            onTap: () => _openBudgetFilterSheet(context),
                            child: Container(
                              height: 50,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 13),
                              decoration: BoxDecoration(
                                color: _budget != _BudgetFilter.all
                                    ? SyncognixColors.brandAccent(context)
                                    : SyncognixColors.cardBg(context),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: _budget != _BudgetFilter.all
                                      ? SyncognixColors.brandAccent(context)
                                      : SyncognixColors.border(context),
                                ),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.tune_rounded,
                                    size: 18,
                                    color: _budget != _BudgetFilter.all
                                        ? SyncognixColors.onBrand(context)
                                        : SyncognixColors.textPrimary(context),
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    _budgetLabel,
                                    style: TextStyle(
                                      color: _budget != _BudgetFilter.all
                                          ? SyncognixColors.onBrand(context)
                                          : SyncognixColors.textPrimary(
                                              context),
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12.5,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Horizontal Category Pill Bar (clean names — zero count clutter)
                      SizedBox(
                        height: 38,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            _CategoryChip(
                              label: 'Discover',
                              selected: _selectedCategory == null,
                              onTap: () =>
                                  setState(() => _selectedCategory = null),
                            ),
                            ...catalog.categories.map(
                              (c) => _CategoryChip(
                                label: c.shortTitle,
                                selected: _selectedCategory == c.slug,
                                onTap: () =>
                                    setState(() => _selectedCategory = c.slug),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              if (!isFiltering) ...[
                // 2. Quick Intent Suggestion Pills (Fiverr / Upwork)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: _quickTags
                          .map(
                            (tag) => ActionChip(
                              backgroundColor:
                                  SyncognixColors.surfaceSoftBg(context),
                              side: BorderSide(
                                color: SyncognixColors.border(context),
                              ),
                              avatar: Icon(
                                Icons.trending_up_rounded,
                                size: 14,
                                color: SyncognixColors.brandAccent(context),
                              ),
                              label: Text(
                                tag,
                                style: TextStyle(
                                  color: SyncognixColors.textPrimary(context),
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              onPressed: () {
                                _searchCtrl.text = tag;
                                setState(() => _query = tag);
                              },
                            ),
                          )
                          .toList(),
                    ),
                  ),
                ),

                // 3. Fiverr / Contra "Popular Right Now" Visual Gig Carousel
                SliverToBoxAdapter(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 2, 20, 10),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                'Popular Right Now',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: Theme.of(context)
                                    .textTheme
                                    .titleLarge
                                    ?.copyWith(fontSize: 19),
                              ),
                            ),
                            const SizedBox(width: 8),
                            const SyncognixBadge(
                              label: 'Pro Verified',
                              icon: Icons.verified_rounded,
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 238,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: popularGigs.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(width: 12),
                          itemBuilder: (context, i) => _MarketplaceGigCard(
                            service: popularGigs[i],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                // 4. Visual Categories Grid / Feed (Zero service counts!)
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 24, 20, 10),
                    child: Text(
                      'BROWSE DISCIPLINES',
                      style: TextStyle(
                        color: SyncognixColors.brandAccent(context),
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  sliver: SliverList.separated(
                    itemCount: catalog.categories.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 12),
                    itemBuilder: (context, index) {
                      final cat = catalog.categories[index];
                      return SpringTapScale(
                        onTap: () => context.push('/services/${cat.slug}'),
                        pressedScale: 0.98,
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
                                  height: 132,
                                  width: double.infinity,
                                  child: Stack(
                                    fit: StackFit.expand,
                                    children: [
                                      Image.asset(
                                        categoryAssetPath(cat.slug),
                                        fit: BoxFit.cover,
                                        filterQuality: FilterQuality.medium,
                                      ),
                                      DecoratedBox(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topCenter,
                                            end: Alignment.bottomCenter,
                                            colors: [
                                              Colors.black
                                                  .withValues(alpha: 0.14),
                                              const Color(0xFF07110D)
                                                  .withValues(alpha: 0.78),
                                            ],
                                          ),
                                        ),
                                      ),
                                      const Positioned(
                                        top: 10,
                                        right: 10,
                                        child: SyncognixMark(
                                          size: 28,
                                          showContainer: true,
                                          forceWhite: true,
                                        ),
                                      ),
                                      Positioned(
                                        left: 12,
                                        bottom: 10,
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 10,
                                            vertical: 4,
                                          ),
                                          decoration: BoxDecoration(
                                            color: const Color(0xFF07110D)
                                                .withValues(alpha: 0.78),
                                            borderRadius:
                                                BorderRadius.circular(999),
                                            border: Border.all(
                                              color: SyncognixColors
                                                  .primaryGreen
                                                  .withValues(alpha: 0.45),
                                            ),
                                          ),
                                          child: Text(
                                            cat.minPrice > 0
                                                ? 'From \$${cat.minPrice} · Pro Verified'
                                                : 'Pro Verified · Fixed Scope',
                                            style: const TextStyle(
                                              color: SyncognixColors.accentText,
                                              fontSize: 11.5,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Padding(
                                  padding: const EdgeInsets.all(14),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              cat.title,
                                              style: TextStyle(
                                                color: SyncognixColors
                                                    .textPrimary(context),
                                                fontWeight: FontWeight.w700,
                                                fontSize: 16.5,
                                              ),
                                            ),
                                          ),
                                          Icon(
                                            Icons.arrow_forward_ios_rounded,
                                            size: 15,
                                            color: SyncognixColors.brandAccent(
                                                context),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        cat.description,
                                        style: TextStyle(
                                          color: SyncognixColors.textSecondary(
                                              context),
                                          fontSize: 13.5,
                                        ),
                                        maxLines: 2,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 148)),
              ] else ...[
                if (filtered.isEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: SyncognixCard(
                        child: Column(
                          children: [
                            Icon(
                              Icons.search_off_rounded,
                              size: 36,
                              color: SyncognixColors.textSecondary(context),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              'No matching services found',
                              style: TextStyle(
                                color: SyncognixColors.textPrimary(context),
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              'Try clearing filters or send a custom project brief.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: SyncognixColors.textSecondary(context),
                                fontSize: 13.5,
                              ),
                            ),
                            const SizedBox(height: 14),
                            SyncognixPrimaryButton(
                              label: 'Request Custom Scope',
                              fullWidth: true,
                              onPressed: () => context.push('/start'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 6, 20, 148),
                    sliver: SliverList.separated(
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: 12),
                      itemBuilder: (context, index) =>
                          _ServiceMarketplaceRowTile(service: filtered[index]),
                    ),
                  ),
              ],
            ],
          );
        },
      ),
    );
  }

  void _openBudgetFilterSheet(BuildContext context) {
    showRightSideDrawer<void>(
      context: context,
      title: 'Filter by Budget',
      subtitle: 'Refine fixed-scope packages',
      leading: Icon(
        Icons.tune_rounded,
        color: SyncognixColors.brandAccent(context),
      ),
      builder: (ctx) => ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        children: [
          _budgetTile(
            ctx,
            _BudgetFilter.all,
            'All Budgets',
            'Explore every fixed-scope discipline',
            Icons.all_inclusive_rounded,
          ),
          _budgetTile(
            ctx,
            _BudgetFilter.under1k,
            'Under \$1,000',
            'Focused sprints, identity & quick launches',
            Icons.bolt_rounded,
          ),
          _budgetTile(
            ctx,
            _BudgetFilter.mid1kTo3k,
            '\$1,000 – \$3,000',
            'Full websites, stores & AI automations',
            Icons.layers_rounded,
          ),
          _budgetTile(
            ctx,
            _BudgetFilter.over3k,
            '\$3,000+',
            'Custom products, cloud & enterprise builds',
            Icons.rocket_launch_rounded,
          ),
        ],
      ),
    );
  }

  Widget _budgetTile(
    BuildContext ctx,
    _BudgetFilter filter,
    String label,
    String subtitle,
    IconData icon,
  ) {
    final selected = _budget == filter;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SyncognixCard(
        highlighted: selected,
        onTap: () {
          HapticFeedback.selectionClick();
          setState(() => _budget = filter);
          Navigator.pop(ctx);
        },
        child: Row(
          children: [
            Container(
              width: 38,
              height: 38,
              decoration: BoxDecoration(
                color: selected
                    ? SyncognixColors.brandAccent(ctx).withValues(alpha: 0.20)
                    : SyncognixColors.surfaceSoftBg(ctx),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                icon,
                size: 19,
                color: SyncognixColors.brandAccent(ctx),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: SyncognixColors.textPrimary(ctx),
                      fontWeight: FontWeight.w700,
                      fontSize: 14.5,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      color: SyncognixColors.textSecondary(ctx),
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            if (selected)
              Icon(
                Icons.check_circle_rounded,
                color: SyncognixColors.brandAccent(ctx),
                size: 20,
              ),
          ],
        ),
      ),
    );
  }
}

class _MarketplaceGigCard extends StatelessWidget {
  final ServiceItem service;
  const _MarketplaceGigCard({required this.service});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 236,
      child: SpringTapScale(
        onTap: () =>
            context.push('/services/${service.categorySlug}/${service.slug}'),
        pressedScale: 0.972,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Container(
            decoration: BoxDecoration(
              color: SyncognixColors.cardBg(context),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: SyncognixColors.border(context)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  height: 122,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      SyncognixEditorialImage(
                        networkUrl: service.imageUrl,
                        fallbackAsset: categoryAssetPath(service.categorySlug),
                        fit: BoxFit.cover,
                      ),
                      Positioned(
                        top: 8,
                        left: 8,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color:
                                const Color(0xFF07110D).withValues(alpha: 0.78),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.verified_rounded,
                                size: 11,
                                color: SyncognixColors.mint,
                              ),
                              SizedBox(width: 4),
                              Text(
                                'Pro',
                                style: TextStyle(
                                  color: SyncognixColors.white,
                                  fontSize: 10.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          service.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: SyncognixColors.textPrimary(context),
                            fontWeight: FontWeight.w700,
                            fontSize: 13.5,
                            height: 1.25,
                          ),
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                service.formattedStartingPrice,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: SyncognixColors.brandAccent(context),
                                  fontWeight: FontWeight.w800,
                                  fontSize: 13.5,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            Icon(
                              Icons.arrow_forward_rounded,
                              size: 15,
                              color: SyncognixColors.brandAccent(context),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _CategoryChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) {
          HapticFeedback.selectionClick();
          onTap();
        },
        selectedColor: SyncognixColors.brandAccent(context),
        backgroundColor: SyncognixColors.cardBg(context),
        side: BorderSide(
          color: selected
              ? SyncognixColors.brandAccent(context)
              : SyncognixColors.border(context),
        ),
        labelStyle: TextStyle(
          color: selected
              ? SyncognixColors.onBrand(context)
              : SyncognixColors.chipText(context),
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}

/// Fiverr-style Horizontal Marketplace Gig Row Card with Thumbnail + Pro Signal + Price
class _ServiceMarketplaceRowTile extends StatelessWidget {
  final ServiceItem service;
  const _ServiceMarketplaceRowTile({required this.service});

  @override
  Widget build(BuildContext context) {
    return SyncognixCard(
      padding: const EdgeInsets.all(12),
      onTap: () =>
          context.push('/services/${service.categorySlug}/${service.slug}'),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 92,
              height: 86,
              child: SyncognixEditorialImage(
                networkUrl: service.imageUrl,
                fallbackAsset: categoryAssetPath(service.categorySlug),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(
                      Icons.verified_rounded,
                      size: 13,
                      color: SyncognixColors.brandAccent(context),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      'Syncognix Pro',
                      style: TextStyle(
                        color: SyncognixColors.accentLabel(context),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 3),
                Text(
                  service.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: SyncognixColors.textPrimary(context),
                    fontWeight: FontWeight.w700,
                    fontSize: 14.5,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      service.formattedStartingPrice,
                      style: TextStyle(
                        color: SyncognixColors.brandAccent(context),
                        fontWeight: FontWeight.w800,
                        fontSize: 13.5,
                      ),
                    ),
                    const Spacer(),
                    Icon(
                      Icons.chevron_right_rounded,
                      color: SyncognixColors.brandAccent(context),
                      size: 18,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
