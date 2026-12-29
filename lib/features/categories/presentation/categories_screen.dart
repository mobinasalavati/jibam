import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database.dart';
import '../../../core/utils/category_icons.dart';
import '../../../core/widgets/app_card.dart';
import '../../../core/widgets/app_scaffold.dart';
import '../../../core/widgets/gradient_button.dart';
import '../../../core/widgets/icon_box.dart';
import '../../../core/widgets/state_views.dart';
import '../../budget/presentation/suggestion_section.dart';
import 'category_form_screen.dart';
import 'providers/categories_provider.dart';
import '../../../core/widgets/help_button.dart';

class CategoriesScreen extends ConsumerWidget {
  const CategoriesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: AppScaffold(
        appBar: AppBar(
          title: const Text('دسته‌ها'),
          actions: const [HelpButton(HelpTopic.categories)],
          bottom: const TabBar(
            tabs: [
              Tab(text: 'هزینه'),
              Tab(text: 'درآمد'),
            ],
          ),
        ),
        bottomAction: Builder(
          builder: (context) => GradientButton(
            icon: Icons.add,
            label: 'دسته جدید',
            onPressed: () {
              final kind = DefaultTabController.of(context).index == 0
                  ? CategoryKind.expense
                  : CategoryKind.income;
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => CategoryFormScreen(kind: kind),
                ),
              );
            },
          ),
        ),
        body: TabBarView(
          children: [
            _CategoryList(
              kindProvider: expenseCategoriesProvider,
              kind: CategoryKind.expense,
              footer: const LimitSuggestionSection(),
            ),
            _CategoryList(
              kindProvider: incomeCategoriesProvider,
              kind: CategoryKind.income,
            ),
          ],
        ),
      ),
    );
  }
}

class _CategoryList extends ConsumerWidget {
  const _CategoryList({
    required this.kindProvider,
    required this.kind,
    this.footer,
  });
  final Widget? footer;
  final StreamProvider<List<Category>> kindProvider;
  final CategoryKind kind;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categoriesAsync = ref.watch(kindProvider);
    return categoriesAsync.when(
      data: (categories) {
        if (categories.isEmpty) {
          return const EmptyState(
            'هنوز دسته‌ای اضافه نکرده‌اید',
            icon: Icons.category_outlined,
          );
        }
        return ListView(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
          children: [
            AppListCard(
              children: [
                for (final category in categories)
                  ListTile(
                    leading: kind == CategoryKind.income
                        ? IconBox.income(iconForCategory(category.icon))
                        : IconBox.expense(iconForCategory(category.icon)),
                    title: Text(category.name),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) =>
                            CategoryFormScreen(kind: kind, category: category),
                      ),
                    ),
                  ),
              ],
            ),
            ?footer,
          ],
        );
      },
      loading: () => const LoadingView(),
      error: (error, _) => ErrorView(error),
    );
  }
}
