import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/syncognix_theme.dart';
import '../../../core/widgets/syncognix_motion.dart';
import '../../../core/widgets/syncognix_widgets.dart';
import '../data/services_repository.dart';

class CategoryServicesScreen extends ConsumerWidget {
  final String categorySlug;
  const CategoryServicesScreen({super.key, required this.categorySlug});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
          final category = catalog.categoryBySlug(categorySlug);
          if (category == null) {
            return const Center(child: Text('Category not found'));
          }
          final services = catalog.servicesByCategory(categorySlug);
          final otherCategories =
              catalog.categories.where((c) => c.slug != categorySlug).toList();

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: SizedBox(
                  height: 176,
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
                              const Color(0xFF07110D).withValues(alpha: 0.88),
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
                              'SERVICES · ${category.shortTitle.toUpperCase()}',
                              style: const TextStyle(
                                color: SyncognixColors.primaryGreen,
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
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 14.5),
              ),
              const SizedBox(height: 16),
              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  SyncognixBadge(label: '${services.length} services'),
                  if (category.minPrice > 0)
                    SyncognixBadge(
                      label: 'Starting at \$${category.minPrice}',
                      icon: Icons.sell_outlined,
                    ),
                ],
              ),
              const SizedBox(height: 22),
              Text(
                'AVAILABLE SERVICES',
                style: TextStyle(
                  color: SyncognixColors.brandAccent(context),
                  fontSize: 11.5,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.1,
                ),
              ),
              const SizedBox(height: 12),
              ...services.map(
                (s) => Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: SyncognixCard(
                    onTap: () => context.push('/services/${s.categorySlug}/${s.slug}'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                s.title,
                                style: TextStyle(
                                  color: SyncognixColors.textPrimary(context),
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15.5,
                                ),
                              ),
                            ),
                            Icon(Icons.chevron_right_rounded,
                                color: SyncognixColors.brandAccent(context)),
                          ],
                        ),
                        if (s.description.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Text(
                            s.description,
                            style: TextStyle(
                              color: SyncognixColors.textSecondary(context),
                              fontSize: 13.5,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            SyncognixBadge(label: s.formattedStartingPrice),
                            const SizedBox(width: 10),
                            Text(
                              '${s.packages.length} packages',
                              style: TextStyle(
                                color: SyncognixColors.textSecondary(context),
                                fontSize: 12,
                              ),
                            ),
                          ],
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
                          style: TextStyle(color: SyncognixColors.chipText(context), fontSize: 12.5),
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
}
