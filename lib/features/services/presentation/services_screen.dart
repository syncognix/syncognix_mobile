import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/syncognix_theme.dart';
import '../../../core/widgets/syncognix_widgets.dart';
import '../data/services_repository.dart';
import '../models/service_models.dart';

class ServicesScreen extends ConsumerStatefulWidget {
  const ServicesScreen({super.key});

  @override
  ConsumerState<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends ConsumerState<ServicesScreen> {
  String _query = '';
  String? _selectedCategory;

  @override
  Widget build(BuildContext context) {
    final catalogAsync = ref.watch(servicesCatalogProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Services & Pricing'),
        actions: [
          TextButton(
            onPressed: () => context.push('/start'),
            child: const Text(
              'Start Brief',
              style: TextStyle(color: SyncognixColors.primaryGreen, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
      body: catalogAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Error loading catalog: $err')),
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
                        onChanged: (v) => setState(() => _query = v),
                        decoration: InputDecoration(
                          hintText: 'Search all 146 services (e.g. Shopify, AI, SEO, AWS)...',
                          prefixIcon: const Icon(Icons.search_rounded, color: SyncognixColors.muted),
                          suffixIcon: _query.isNotEmpty
                              ? IconButton(
                                  icon: const Icon(Icons.clear_rounded),
                                  onPressed: () => setState(() => _query = ''),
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
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(20, 8, 20, 10),
                    child: Text(
                      '11 CONNECTED DISCIPLINES',
                      style: TextStyle(
                        color: SyncognixColors.primaryGreen,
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
                      return SyncognixCard(
                        onTap: () => context.push('/services/${cat.slug}'),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    cat.title,
                                    style: const TextStyle(
                                      color: SyncognixColors.white,
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16.5,
                                    ),
                                  ),
                                ),
                                const Icon(Icons.arrow_forward_ios_rounded,
                                    size: 15, color: SyncognixColors.primaryGreen),
                              ],
                            ),
                            const SizedBox(height: 6),
                            Text(
                              cat.description,
                              style: const TextStyle(
                                color: SyncognixColors.muted,
                                fontSize: 13.5,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 10),
                            Row(
                              children: [
                                SyncognixBadge(label: '${cat.serviceCount} services'),
                                const SizedBox(width: 8),
                                if (cat.minPrice > 0)
                                  Text(
                                    'From \$${cat.minPrice}',
                                    style: const TextStyle(
                                      color: SyncognixColors.accentText,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 12.5,
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
                const SliverToBoxAdapter(child: SizedBox(height: 28)),
              ] else ...[
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 10),
                    child: Text(
                      'Showing ${filtered.length} service${filtered.length == 1 ? '' : 's'}',
                      style: const TextStyle(
                        color: SyncognixColors.muted,
                        fontSize: 12.5,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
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
        selectedColor: SyncognixColors.primaryGreen,
        backgroundColor: SyncognixColors.surface,
        side: BorderSide(
          color: selected ? SyncognixColors.primaryGreen : SyncognixColors.line,
        ),
        labelStyle: TextStyle(
          color: selected ? SyncognixColors.background : SyncognixColors.mist,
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
                  style: const TextStyle(
                    color: SyncognixColors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15.5,
                  ),
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: SyncognixColors.primaryGreen, size: 20),
            ],
          ),
          if (service.description.isNotEmpty) ...[
            const SizedBox(height: 6),
            Text(
              service.description,
              style: const TextStyle(color: SyncognixColors.muted, fontSize: 13),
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
                style: const TextStyle(color: SyncognixColors.muted, fontSize: 12),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
