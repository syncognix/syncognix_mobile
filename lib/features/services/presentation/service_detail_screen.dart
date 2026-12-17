import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../public_pages/presentation/contact_and_brief_screens.dart';
import '../../../core/services/google_play_billing_service.dart';
import '../../../core/theme/syncognix_theme.dart';
import '../../../core/widgets/glass_art.dart';
import '../../../core/widgets/syncognix_widgets.dart';
import '../data/services_repository.dart';
import '../models/service_models.dart';
import 'services_screen.dart';

class ServiceDetailScreen extends ConsumerStatefulWidget {
  const ServiceDetailScreen(
      {super.key, required this.categorySlug, required this.serviceSlug});
  final String categorySlug;
  final String serviceSlug;
  @override
  ConsumerState<ServiceDetailScreen> createState() =>
      _ServiceDetailScreenState();
}

class _ServiceDetailScreenState extends ConsumerState<ServiceDetailScreen> {
  int? _selected;
  @override
  void didUpdateWidget(ServiceDetailScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.serviceSlug != widget.serviceSlug) _selected = null;
  }

  void _scope(ServiceItem service, ServicePackage package) {
    context.push('/start',
        extra: ScopeSelection(
          package.scopeKey,
          '${service.title} · ${package.name}',
          'USD ${package.formattedPrice}',
          guidance: package.scopeGuidance,
        ));
  }

  void _checkout(ServiceItem service, ServicePackage package) {
    if (package.price <= 0 || package.playProductId == null) {
      _scope(service, package);
      return;
    }
    showGooglePlayCheckoutSheet(
        context,
        ref,
        PlayPurchaseItem(
          productId: package.playProductId!,
          title: '${service.title} · ${package.name}',
          subtitle: package.billing == 'one-time'
              ? 'One-time purchase'
              : package.billing == '/yr'
                  ? 'Annual subscription'
                  : 'Monthly subscription',
          displayPrice: 'USD ${package.formattedPrice}',
          terms: package.description,
          isSubscription: package.billing != 'one-time',
        ));
  }

  @override
  Widget build(BuildContext context) {
    final data = ref.watch(servicesCatalogProvider);
    final services = data.valueOrNull;
    final service =
        services?.serviceBySlug(widget.categorySlug, widget.serviceSlug);
    if (services == null || service == null) {
      return Scaffold(
          appBar: AppBar(title: const Text('Service details')),
          body: Center(
              child: data.isLoading
                  ? const CircularProgressIndicator()
                  : SyncognixErrorCard(
                      message: data.hasError
                          ? 'Could not load service details.'
                          : 'This service is unavailable.',
                      onRetry: () {
                        if (data.hasError) {
                          ref.invalidate(servicesCatalogProvider);
                        } else {
                          context.go('/services');
                        }
                      })));
    }
    final options = service.packages;
    final selected = _selected ??
        options.indexWhere((p) => p.popular).clamp(0, options.length);
    final pkg = options.elementAtOrNull(selected);
    final related = services
        .servicesByCategory(service.categorySlug)
        .where((s) => s.slug != service.slug)
        .take(3);
    final type = Theme.of(context).textTheme;
    final small = MediaQuery.sizeOf(context).height < 500;
    final contact = TextButton.icon(
        onPressed: () =>
            pkg == null ? context.push('/start') : _scope(service, pkg),
        icon: const Icon(Icons.edit_note_rounded),
        label: const Text('Request a custom scope'));
    final action = pkg == null
        ? null
        : SyncognixPrimaryButton(
            label: pkg.price <= 0 || pkg.playProductId == null
                ? service.slug == 'blockchain-development'
                    ? 'Request eligibility review'
                    : 'Request written scope'
                : 'Review ${pkg.name} · ${pkg.formattedPrice}',
            fullWidth: true,
            onPressed: () => _checkout(service, pkg),
          );
    return Scaffold(
      appBar: AppBar(
        title: Text(
            services.categoryBySlug(service.categorySlug)?.shortTitle ??
                'Service details',
            overflow: TextOverflow.ellipsis),
      ),
      bottomNavigationBar: small || action == null
          ? null
          : SafeArea(
              top: false,
              minimum: const EdgeInsets.fromLTRB(18, 8, 18, 12),
              child: Align(
                  heightFactor: 1,
                  child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 724),
                      child: action))),
      body: SafeArea(
          top: false,
          child: ResponsiveContent(
              maxWidth: 760,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
                children: [
                  GlassBanner(service.slug, height: small ? 132 : 205),
                  const SizedBox(height: 20),
                  Text(service.title, style: type.headlineMedium),
                  const SizedBox(height: 8),
                  Text(service.description, style: type.bodyLarge),
                  if (pkg != null) ...[
                    const SizedBox(height: 28),
                    Text('Choose a package', style: type.titleLarge),
                    const SizedBox(height: 10),
                    Wrap(spacing: 8, runSpacing: 6, children: [
                      for (int i = 0; i < options.length; i++)
                        ChoiceChip(
                          label: Text(options[i].name),
                          selected: selected == i,
                          onSelected: (_) => setState(() => _selected = i),
                        ),
                    ]),
                    const SizedBox(height: 12),
                    SyncognixCard(
                        highlighted: true,
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(pkg.name, style: type.titleMedium),
                              const SizedBox(height: 6),
                              Semantics(
                                  liveRegion: true,
                                  child: Text(pkg.formattedPrice,
                                      style: type.headlineSmall?.copyWith(
                                          fontWeight: FontWeight.bold))),
                              if (pkg.description.isNotEmpty)
                                Text(pkg.description),
                              _Checklist(pkg.features),
                              if (pkg.scopeGuidance.isNotEmpty) ...[
                                const Divider(height: 28),
                                Text(pkg.scopeGuidance),
                              ],
                            ])),
                    if (small && action != null)
                      Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: action),
                  ],
                  if (pkg == null || pkg.playProductId != null)
                    Align(alignment: Alignment.centerLeft, child: contact),
                  if (service.deliverables.isNotEmpty) ...[
                    const SizedBox(height: 20),
                    Text('What we deliver', style: type.titleLarge),
                    _Checklist(service.deliverables),
                  ],
                  if (service.problem.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    Text('How it helps', style: type.titleLarge),
                    const SizedBox(height: 10),
                    Text(service.problem, style: type.bodyLarge),
                  ],
                  if (service.faqs.isNotEmpty) ...[
                    const SizedBox(height: 28),
                    Text('Common questions', style: type.titleLarge),
                    const SizedBox(height: 8),
                    for (final faq in service.faqs)
                      ExpansionTile(
                        tilePadding: EdgeInsets.zero,
                        title: Text(faq.question),
                        childrenPadding: const EdgeInsets.only(bottom: 16),
                        expandedCrossAxisAlignment: CrossAxisAlignment.start,
                        children: [Text(faq.answer, style: type.bodyLarge)],
                      ),
                  ],
                  const SizedBox(height: 28),
                  Text('Related services', style: type.titleLarge),
                  const SizedBox(height: 8),
                  for (final item in related) ServiceRow(item),
                  TextButton(
                      onPressed: () =>
                          context.push('/services/${service.categorySlug}'),
                      child: const Text('View this category')),
                ],
              ))),
    );
  }
}

class _Checklist extends StatelessWidget {
  const _Checklist(this.items);
  final List<String> items;
  @override
  Widget build(BuildContext context) => Column(children: [
        for (final line in items)
          Padding(
              padding: const EdgeInsets.only(top: 12),
              child:
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Icon(Icons.check_circle_outline_rounded,
                    size: 20, color: SyncognixColors.brandAccent(context)),
                const SizedBox(width: 10),
                Expanded(
                    child: Text(line,
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: SyncognixColors.textPrimary(context)))),
              ])),
      ]);
}
