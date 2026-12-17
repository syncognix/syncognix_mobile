import 'package:flutter/material.dart';
import 'services_screen.dart';

class CategoryServicesScreen extends StatelessWidget {
  const CategoryServicesScreen({super.key, required this.categorySlug});
  final String categorySlug;
  @override
  Widget build(BuildContext context) =>
      ServicesScreen(categorySlug: categorySlug);
}
