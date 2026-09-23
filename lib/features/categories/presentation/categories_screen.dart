import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/category_icons.dart';
import 'category_form_screen.dart';
import 'providers/categories_provider.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text('دسته‌ها'),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'هزینه'),
              Tab(text: 'درآمد'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _CategoryList(
              kindProvider: expenseCategoriesProvider,
              kind: CategoryKind.expense,
            ),
            _CategoryList(
              kindProvider: incomeCategoriesProvider,
              kind: CategoryKind.income,
            ),
          ],
        ),
        floatingActionButton: Builder(
          builder: (context) {
            final controller = DefaultTabController.of(context);
            return AnimatedBuilder(
              animation: controller,
              builder: (context, _) {
                final kind = controller.index == 0
                    ? CategoryKind.expense
                    : CategoryKind.income;
                return FloatingActionButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => CategoryFormScreen(kind: kind),
                    ),
                  ),
                  child: const Icon(Icons.add),
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _CategoryList extends ConsumerWidget {
  const _CategoryList({required this.kindProvider, required this.kind});
  final StreamProvider<List<Category>> kindProvider;
  final CategoryKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(kindProvider);
    return categoriesAsync.when(
      data: (categories) {
        if (categories.isEmpty) {
          return const Center(child: Text('هنوز دسته‌ای اضافه نکرده‌اید'));
        }
        return ListView.builder(
          itemCount: categories.length,
          itemBuilder: (context, index) {
            final category = categories[index];
            return ListTile(
              leading: Icon(iconForCategory(category.icon)),
              title: Text(category.name),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) =>
                      CategoryFormScreen(kind: kind, category: category),
                ),
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, _) => Center(child: Text('خطا: $error')),
    );
  }
}
