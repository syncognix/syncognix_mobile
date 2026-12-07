import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/syncognix_theme.dart';
import '../../../core/widgets/syncognix_motion.dart';
import '../../../core/widgets/syncognix_widgets.dart';
import '../data/services_repository.dart';
import '../models/service_models.dart';

class ServicesScreen extends ConsumerStatefulWidget {
  const ServicesScreen({super.key});

  @override
  ConsumerState<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends ConsumerState<ServicesScreen> {
  final _searchCtrl = TextEditingController();
  String _query = '';
  String? _selectedCategory;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final catalogAsync = ref.watch(servicesCatalogProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Services & Pricing'),
        actions: [
          TextButton(
            onPressed: () => context.push('/start'),
            child: Text(
              'Start Brief',
              style: TextStyle(color: SyncognixColors.brandAccent(context), fontWeight: FontWeight.w700),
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
              message: 'Could not load the Syncognix services catalog.',
              onRetry: () => ref.invalidate(servicesCatalogProvider),
            ),
          ),
        ),
        data: (catalog) {
          final filtered = catalog.services.where((s) {
            final matchesCat = _selectedCategory == null || s.categorySlug == _selectedCategory;
            if (!matchesCat) return false;
            if (_query.trim().isEmpty) return true;
            final q = _query.toLowerCase();
            return s.title.toLowerCase().contains(q) ||
                s.description.toLowerCase().contains(q) ||
                s.categorySlug.toLowerCase().contains(q);
          }).toList();

          return CustomScrollView(
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SyncognixBadge(
                        label: '${catalog.services.length} services · ${catalog.categories.length} disciplines',
                      ),
                      const SizedBox(height: 12),
                      TextField(
                        controller: _searchCtrl,
                        onChanged: (v) => setState(() => _query = v),
                        decoration: InputDecoration(
                          hintText: 'Search all 146 services (e.g. Shopify, AI, SEO, AWS)...',
                          prefixIcon: Icon(Icons.search_rounded, color: SyncognixColors.textSecondary(context)),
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
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 38,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            _CategoryChip(
                              label: 'All (${catalog.services.length})',
                              selected: _selectedCategory == null,
                              onTap: () => setState(() => _selectedCategory = null),
                            ),
                            ...catalog.categories.map(
                              (c) => _CategoryChip(
                                label: '${c.shortTitle} (${c.serviceCount})',
                                selected: _selectedCategory == c.slug,
                                onTap: () => setState(() => _selectedCategory = c.slug),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_query.isEmpty && _selectedCategory == null) ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 10),
                    child: Text(
                      '11 CONNECTED DISCIPLINES',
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
                                              Colors.black.withValues(alpha: 0.14),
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
                                              color: SyncognixColors.primaryGreen
                                                  .withValues(alpha: 0.45),
                                            ),
                                          ),
                                          child: Text(
                                            cat.minPrice > 0
                                                ? '${cat.serviceCount} services · From \$${cat.minPrice}'
                                                : '${cat.serviceCount} services',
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
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              cat.title,
                                              style: TextStyle(
                                                color: SyncognixColors.textPrimary(
                                                    context),
                                                fontWeight: FontWeight.w700,
                                                fontSize: 16.5,
                                              ),
                                            ),
                                          ),
                                          Icon(
                                            Icons.arrow_forward_ios_rounded,
                                            size: 15,
                                            color:
                                                SyncognixColors.brandAccent(context),
                                          ),
                                        ],
                                      ),
                                      const SizedBox(height: 5),
                                      Text(
                                        cat.description,
                                        style: TextStyle(
                                          color:
                                              SyncognixColors.textSecondary(context),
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
                const SliverToBoxAdapter(child: SizedBox(height: 112)),
              ] else ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                    child: Text(
                      'Showing ${filtered.length} service${filtered.length == 1 ? '' : 's'}',
                      style: TextStyle(
                        color: SyncognixColors.textSecondary(context),
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 112),
                  sliver: SliverList.separated(
                    itemCount: filtered.length,
                    separatorBuilder: (_, __) => const SizedBox(height: 10),
                    itemBuilder: (context, index) => _ServiceListTile(service: filtered[index]),
                  ),
                ),
              ],
            ],
          );
        },
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _CategoryChip({required this.label, required this.selected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) => onTap(),
        selectedColor: SyncognixColors.brandAccent(context),
        backgroundColor: SyncognixColors.cardBg(context),
        side: BorderSide(
          color: selected ? SyncognixColors.brandAccent(context) : SyncognixColors.border(context),
        ),
        labelStyle: TextStyle(
          color: selected ? SyncognixColors.onBrand(context) : SyncognixColors.chipText(context),
          fontWeight: FontWeight.w600,
          fontSize: 12,
        ),
      ),
    );
  }
}

class _ServiceListTile extends StatelessWidget {
  final ServiceItem service;
  const _ServiceListTile({required this.service});

  @override
  Widget build(BuildContext context) {
    return SyncognixCard(
      onTap: () => context.push('/services/${service.categorySlug}/${service.slug}'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  service.title,
                  style: TextStyle(
                    color: SyncognixColors.textPrimary(context),
                    fontWeight: FontWeight.w700,
                    fontSize: 15.5,
                  ),
                ),
              ),
              Icon(Icons.chevron_right_rounded,
                  color: SyncognixColors.brandAccent(context), size: 20),
            ],
          ),
          if (service.description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              service.description,
              style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 13),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              SyncognixBadge(label: service.formattedStartingPrice),
              const SizedBox(width: 8),
              Text(
                '${service.packages.length} packages',
                style: TextStyle(color: SyncognixColors.textSecondary(context), fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
