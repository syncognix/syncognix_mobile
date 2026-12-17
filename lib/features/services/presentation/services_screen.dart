import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/theme/syncognix_theme.dart';
import '../../../core/widgets/glass_art.dart';
import '../../../core/widgets/syncognix_widgets.dart';
import '../../syncpulse/syncpulse_agent.dart';
import '../data/services_repository.dart';
import '../models/service_models.dart';

enum Budget {
  any('Any budget'),
  small(r'Under $1,000'),
  mid(r'$1,000 to $3,000'),
  large(r'Over $3,000');

  const Budget(this.label);
  final String label;
  bool accepts(int price) => switch (this) {
        any => true,
        small => price > 0 && price < 1000,
        mid => price >= 1000 && price <= 3000,
        large => price > 3000,
      };
}

enum _Sort {
  featured('Featured'),
  low('Lowest price'),
  high('Highest price');

  const _Sort(this.label);
  final String label;
}

String _normalize(String text) =>
    text.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), ' ').trim();

List<ServiceItem> matchingServices(
  ServicesCatalog catalog, {
  String? category,
  String query = '',
  Budget budget = Budget.any,
}) {
  final terms = _normalize(query).split(' ');
  final categories = {
    for (final c in catalog.categories)
      c.slug: _normalize('${c.title} ${c.shortTitle}')
  };
  return catalog.services.where((s) {
    if (category != null && s.categorySlug != category ||
        !budget.accepts(s.startingPrice)) {
      return false;
    }
    if (terms.first.isEmpty) return true;
    final text = _normalize(
        '${s.title} ${s.slug} ${categories[s.categorySlug]} ${s.description}');
    return terms.every(text.contains);
  }).toList();
}

/// A category link opens the same searchable, sortable list as the main tab.
class ServicesScreen extends ConsumerStatefulWidget {
  const ServicesScreen({super.key, this.categorySlug});
  final String? categorySlug;

  @override
  ConsumerState<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends ConsumerState<ServicesScreen> {
  final _search = TextEditingController();
  Budget _budget = Budget.any;
  _Sort _sort = _Sort.featured;
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    _search.dispose();
    super.dispose();
  }

  void _update(VoidCallback change) {
    setState(change);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  void _reset() => _update(() {
        _search.clear();
        _sort = _Sort.featured;
        _budget = Budget.any;
      });

  Future<void> _filter() async {
    FocusScope.of(context).unfocus();
    var price = _budget;
    var order = _sort;
    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (sheet) => StatefulBuilder(
          builder: (context, change) => SafeArea(
                top: false,
                child: SingleChildScrollView(
                    padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                    child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text('Starting price',
                              style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 8),
                          Wrap(spacing: 8, children: [
                            for (final v in Budget.values)
                              ChoiceChip(
                                  label: Text(v.label),
                                  selected: price == v,
                                  onSelected: (_) => change(() => price = v))
                          ]),
                          const SizedBox(height: 16),
                          Text('Sort by',
                              style: Theme.of(context).textTheme.titleLarge),
                          const SizedBox(height: 8),
                          Wrap(spacing: 8, children: [
                            for (final v in _Sort.values)
                              ChoiceChip(
                                  label: Text(v.label),
                                  selected: order == v,
                                  onSelected: (_) => change(() => order = v))
                          ]),
                          const SizedBox(height: 20),
                          SyncognixPrimaryButton(
                              label: 'Show services',
                              fullWidth: true,
                              onPressed: () => Navigator.pop(sheet, true)),
                          Center(
                              child: TextButton(
                                  onPressed: () => change(() {
                                        price = Budget.any;
                                        order = _Sort.featured;
                                      }),
                                  child: const Text('Reset filters'))),
                        ])),
              )),
    );
    if (mounted && result == true) {
      _update(() {
        _budget = price;
        _sort = order;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final catalog = ref.watch(servicesCatalogProvider);
    final slug = widget.categorySlug;
    final category =
        slug == null ? null : catalog.valueOrNull?.categoryBySlug(slug);
    final filtered = _budget != Budget.any || _sort != _Sort.featured;
    final insets = MediaQuery.viewInsetsOf(context);
    final compactSearch = insets.bottom > 0 &&
        MediaQuery.sizeOf(context).height - insets.bottom < 300;
    return Scaffold(
      appBar: compactSearch
          ? null
          : AppBar(
              title: Text(category?.shortTitle ?? 'Explore Services',
                  overflow: TextOverflow.ellipsis),
              actions: [
                const SyncPulseFloatingButton(),
                IconButton(
                    tooltip: 'Start a project',
                    onPressed: () => context.push('/start'),
                    icon: const Icon(Icons.edit_note_rounded)),
              ],
            ),
      body: SafeArea(
          top: compactSearch,
          bottom: slug != null,
          child: ResponsiveContent(
              maxWidth: 960,
              child: catalog.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, __) => Center(
                    child: SyncognixErrorCard(
                        message: 'Could not load services.',
                        onRetry: () =>
                            ref.invalidate(servicesCatalogProvider))),
                data: (data) {
                  if (slug != null && category == null) {
                    return Center(
                        child: TextButton(
                            onPressed: () => context.go('/services'),
                            child: const Text('Browse available services')));
                  }
                  final services = matchingServices(data,
                      category: slug, query: _search.text, budget: _budget);
                  if (_sort != _Sort.featured) {
                    services.sort((a, b) {
                      if (a.startingPrice == 0 || b.startingPrice == 0) {
                        return (b.startingPrice > 0 ? 1 : 0) -
                            (a.startingPrice > 0 ? 1 : 0);
                      }
                      final byPrice =
                          a.startingPrice.compareTo(b.startingPrice);
                      return byPrice == 0
                          ? a.title.compareTo(b.title)
                          : (_sort == _Sort.low ? byPrice : -byPrice);
                    });
                  }
                  final browse =
                      slug == null && !filtered && _search.text.trim().isEmpty;
                  return Column(children: [
                    Padding(
                        padding: compactSearch
                            ? const EdgeInsets.symmetric(horizontal: 12)
                            : const EdgeInsets.fromLTRB(18, 8, 18, 10),
                        child: Row(children: [
                          Expanded(
                              child: TextField(
                            controller: _search,
                            textInputAction: TextInputAction.search,
                            onChanged: (_) => _update(() {}),
                            decoration: InputDecoration(
                                hintText: 'Search services',
                                isDense: compactSearch,
                                prefixIcon: const Icon(Icons.search_rounded),
                                suffixIcon: _search.text.isEmpty
                                    ? null
                                    : IconButton(
                                        tooltip: 'Clear search',
                                        icon: const Icon(Icons.close_rounded),
                                        onPressed: () =>
                                            _update(_search.clear))),
                          )),
                          const SizedBox(width: 10),
                          IconButton.filledTonal(
                              tooltip: 'Filter and sort',
                              onPressed: _filter,
                              icon: Badge(
                                  isLabelVisible: filtered,
                                  child: const Icon(Icons.tune_rounded))),
                        ])),
                    Expanded(
                        child: CustomScrollView(
                      controller: _scroll,
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      slivers: [
                        if (filtered)
                          SliverToBoxAdapter(
                              child: Padding(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 18),
                                  child: Wrap(spacing: 8, children: [
                                    if (_budget != Budget.any)
                                      InputChip(
                                          label: Text(_budget.label),
                                          onDeleted: () => _update(
                                              () => _budget = Budget.any)),
                                    if (_sort != _Sort.featured)
                                      InputChip(
                                          label: Text(_sort.label),
                                          onDeleted: () => _update(
                                              () => _sort = _Sort.featured)),
                                  ]))),
                        if (browse)
                          SliverToBoxAdapter(
                              child: Padding(
                            padding: const EdgeInsets.fromLTRB(18, 4, 18, 6),
                            child: LayoutBuilder(builder: (context, box) {
                              final columns = box.maxWidth > 740
                                  ? 3
                                  : box.maxWidth > 450
                                      ? 2
                                      : 1;
                              final width =
                                  (box.maxWidth - (columns - 1) * 10) / columns;
                              return Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  children: [
                                    for (final c in data.categories)
                                      SizedBox(
                                          width: width,
                                          child: SyncognixCard(
                                            onTap: () => context
                                                .push('/services/${c.slug}'),
                                            padding: const EdgeInsets.symmetric(
                                                horizontal: 14, vertical: 8),
                                            child: Row(children: [
                                              GlassArt(c.slug, size: 62),
                                              const SizedBox(width: 14),
                                              Expanded(
                                                  child: Text(c.shortTitle,
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .titleMedium
                                                          ?.copyWith(
                                                              fontWeight:
                                                                  FontWeight
                                                                      .w700))),
                                              const Icon(
                                                  Icons.chevron_right_rounded,
                                                  size: 20),
                                            ]),
                                          )),
                                  ]);
                            }),
                          )),
                        if (category != null &&
                            _search.text.isEmpty &&
                            !filtered)
                          SliverToBoxAdapter(
                              child: Padding(
                            padding: const EdgeInsets.fromLTRB(18, 4, 18, 0),
                            child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GlassBanner(category.slug, height: 165),
                                  const SizedBox(height: 18),
                                  Text(category.title,
                                      style: Theme.of(context)
                                          .textTheme
                                          .headlineMedium),
                                  const SizedBox(height: 8),
                                  Text(category.description,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodyLarge),
                                ]),
                          )),
                        SliverToBoxAdapter(
                            child: Padding(
                                padding:
                                    const EdgeInsets.fromLTRB(20, 20, 20, 10),
                                child: Text(
                                    browse
                                        ? 'All services'
                                        : services.isEmpty
                                            ? 'No matching services'
                                            : category != null
                                                ? 'Services & pricing'
                                                : 'Search results',
                                    style: Theme.of(context)
                                        .textTheme
                                        .titleLarge))),
                        if (services.isEmpty)
                          SliverToBoxAdapter(
                              child: Padding(
                                  padding: const EdgeInsets.all(20),
                                  child: Column(children: [
                                    const Text(
                                        'Try a different keyword or clear your filters.'),
                                    const SizedBox(height: 14),
                                    SyncognixOutlineButton(
                                        label: 'Clear search and filters',
                                        onPressed: _reset),
                                  ]))),
                        SliverPadding(
                            padding: const EdgeInsets.fromLTRB(18, 0, 18, 28),
                            sliver: SliverList.builder(
                              itemCount: services.length,
                              itemBuilder: (_, index) =>
                                  ServiceRow(services[index]),
                            )),
                      ],
                    )),
                  ]);
                },
              ))),
    );
  }
}

class ServiceRow extends StatelessWidget {
  final ServiceItem service;
  const ServiceRow(this.service, {super.key});
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 5),
        child: SyncognixCard(
          onTap: () =>
              context.push('/services/${service.categorySlug}/${service.slug}'),
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 14),
          child: Row(children: [
            GlassArt(service.slug, size: 60),
            const SizedBox(width: 14),
            Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text(service.title,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w700, height: 1.24)),
                  const SizedBox(height: 6),
                  Text(service.formattedStartingPrice,
                      style: TextStyle(
                          color: SyncognixColors.brandAccent(context),
                          fontWeight: FontWeight.w600)),
                ])),
            const SizedBox(width: 6),
            const Icon(Icons.chevron_right_rounded, size: 18),
          ]),
        ),
      );
}
