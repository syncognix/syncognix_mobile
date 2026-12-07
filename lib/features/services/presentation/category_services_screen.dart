import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/syncognix_theme.dart';
import '../../../core/widgets/syncognix_motion.dart';
import '../../../core/widgets/syncognix_widgets.dart';
import '../data/services_repository.dart';

enum _CategorySort { featured, priceLow, priceHigh }

class CategoryServicesScreen extends ConsumerStatefulWidget {
  final String categorySlug;
  const CategoryServicesScreen({super.key, required this.categorySlug});

  @override
  ConsumerState<CategoryServicesScreen> createState() =>
      _CategoryServicesScreenState();
}

class _CategoryServicesScreenState
    extends ConsumerState<CategoryServicesScreen> {
  _CategorySort _sort = _CategorySort.featured;

  @override
  Widget build(BuildContext context) {
    final catalogAsync = ref.watch(servicesCatalogProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Discipline')),
      body: catalogAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, __) => Padding(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: SyncognixErrorCard(
              message: 'Could not load services for this discipline.',
              onRetry: () => ref.invalidate(servicesCatalogProvider),
            ),
          ),
        ),
        data: (catalog) {
          final category = catalog.categoryBySlug(widget.categorySlug);
          if (category == null) {
            return const Center(child: Text('Category not found'));
          }
          final services =
              List.of(catalog.servicesByCategory(widget.categorySlug));
          if (_sort == _CategorySort.priceLow) {
            services.sort((a, b) => a.startingPrice.compareTo(b.startingPrice));
          } else if (_sort == _CategorySort.priceHigh) {
            services.sort((a, b) => b.startingPrice.compareTo(a.startingPrice));
          }

          final otherCategories = catalog.categories
              .where((c) => c.slug != widget.categorySlug)
              .toList();

          return ListView(
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 36),
            children: [
              // 1. Visual Hero Banner
              ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: SizedBox(
                  height: 184,
                  width: double.infinity,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      Image.asset(
                        categoryAssetPath(category.slug),
                        fit: BoxFit.cover,
                        filterQuality: FilterQuality.medium,
                      ),
                      DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: 0.16),
                              const Color(0xFF07110D).withValues(alpha: 0.90),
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
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              category.shortTitle.toUpperCase(),
                              style: const TextStyle(
                                color: SyncognixColors.mint,
                                fontSize: 11,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 1.0,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              category.title,
                              style: const TextStyle(
                                color: SyncognixColors.white,
                                fontSize: 23,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                category.description,
                style: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(fontSize: 14.5),
              ),
              const SizedBox(height: 14),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  const SyncognixBadge(
                    label: 'Syncognix Pro',
                    icon: Icons.verified_rounded,
                  ),
                  if (category.minPrice > 0)
                    SyncognixBadge(
                      label: 'Starting at \$${category.minPrice}',
                      icon: Icons.sell_outlined,
                    ),
                ],
              ),
              const SizedBox(height: 18),

              // 2. Fiverr / Upwork Quick Sort Pills
              SizedBox(
                height: 38,
                child: ListView(
                  scrollDirection: Axis.horizontal,
                  children: [
                    _sortChip(context, _CategorySort.featured, 'Featured'),
                    const SizedBox(width: 8),
                    _sortChip(
                        context, _CategorySort.priceLow, 'Price: Low → High'),
                    const SizedBox(width: 8),
                    _sortChip(
                        context, _CategorySort.priceHigh, 'Price: High → Low'),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 3. Fiverr-Style Visual Gig Cards
              ...services.map(
                (s) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SyncognixCard(
                    padding: const EdgeInsets.all(12),
                    onTap: () =>
                        context.push('/services/${s.categorySlug}/${s.slug}'),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: SizedBox(
                            width: 96,
                            height: 88,
                            child: SyncognixEditorialImage(
                              networkUrl: s.imageUrl,
                              fallbackAsset: categoryAssetPath(s.categorySlug),
                              fit: BoxFit.cover,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: SyncognixColors.textPrimary(context),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                  height: 1.25,
                                ),
                              ),
                              if (s.description.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  s.description,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color:
                                        SyncognixColors.textSecondary(context),
                                    fontSize: 12.5,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      s.formattedStartingPrice,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color:
                                            SyncognixColors.brandAccent(context),
                                        fontWeight: FontWeight.w800,
                                        fontSize: 13.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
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
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'EXPLORE OTHER DISCIPLINES',
                style: TextStyle(
                  color: SyncognixColors.brandAccent(context),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: otherCategories
                    .map(
                      (c) => ActionChip(
                        backgroundColor: SyncognixColors.cardBg(context),
                        side: BorderSide(color: SyncognixColors.border(context)),
                        label: Text(
                          c.shortTitle,
                          style: TextStyle(
                            color: SyncognixColors.chipText(context),
                            fontSize: 12.5,
                          ),
                        ),
                        onPressed: () => context.push('/services/${c.slug}'),
                      ),
                    )
                    .toList(),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _sortChip(BuildContext context, _CategorySort value, String label) {
    final selected = _sort == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) {
        HapticFeedback.selectionClick();
        setState(() => _sort = value);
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
    );
  }
}
