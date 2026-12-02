import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../models/service_models.dart';

ServicesCatalog _parseCatalog(String raw) {
  final map = jsonDecode(raw) as Map<String, dynamic>;
  final categories = (map['categories'] as List<dynamic>)
      .map((e) => ServiceCategory.fromJson(e as Map<String, dynamic>))
      .toList();
  final services = (map['services'] as List<dynamic>)
      .map((e) => ServiceItem.fromJson(e as Map<String, dynamic>))
      .toList();
  return ServicesCatalog(categories: categories, services: services);
}

class ServicesRepository {
  ServicesCatalog? _cache;

  Future<ServicesCatalog> loadCatalog() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString('assets/data/services_catalog.json');
    _cache = await compute(_parseCatalog, raw);
    return _cache!;
  }
}

final servicesRepositoryProvider = Provider<ServicesRepository>((ref) {
  return ServicesRepository();
});

final servicesCatalogProvider = FutureProvider<ServicesCatalog>((ref) {
  return ref.read(servicesRepositoryProvider).loadCatalog();
});
