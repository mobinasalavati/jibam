import 'package:flutter/material.dart';

import '../../../core/database/database.dart';
import '../../../core/theme/app_palette.dart';
import '../../../core/utils/date_format.dart';
import '../../../core/widgets/app_card.dart';
import '../../investments/presentation/sale_form_screen.dart';
import '../../transactions/presentation/transaction_form_screen.dart';
import '../data/goal_repository.dart';

// These run on the page's context: the goal's own card goes away as soon as
// it is marked done.

enum _Source { sellNow, sold, other }

/// Asks where the money came from and marks [goal] as bought.
Future<void> buyGoal(
  BuildContext context,
  GoalRepository repository,
  Goal goal,
) async {
  final source = await showDialog<_Source>(
    context: context,
    builder: (context) => SimpleDialog(
      title: const Text('پولش از کجا آمد؟'),
      children: [
        for (final (value, label) in const [
          (_Source.sellNow, 'الان سرمایه می‌فروشم'),
          (_Source.sold, 'فروشش را قبلاً ثبت کرده‌ام'),
          (_Source.other, 'از پول دیگر'),
        ])
          SimpleDialogOption(
            onPressed: () => Navigator.of(context).pop(value),
            child: Text(label),
          ),
        SimpleDialogOption(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('انصراف'),
        ),
      ],
    ),
  );
  if (source == null || !context.mounted) return;
  await repository.markDone(
    goal.id,
    date: DateTime.now(),
    salePending: source == _Source.sellNow,
  );
  if (source != _Source.sellNow || !context.mounted) return;
  await recordSales(context, repository, goal);
}

/// The sale form, again for as long as there is another sale.
Future<void> recordSales(
  BuildContext context,
  GoalRepository repository,
  Goal goal,
) async {
  while (true) {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(builder: (_) => SaleFormScreen(note: goal.name)),
    );
    if (saved != true) return;
    await repository.settleSale(goal.id);
    if (!context.mounted) return;
    final more = await _ask(context, 'فروش دیگری هم داری؟', yes: 'بله', no: 'خیر');
    if (!more || !context.mounted) return;
  }
}

Future<bool> _ask(
  BuildContext context,
  String question, {
  required String yes,
  required String no,
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        content: Text(question),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(no),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(yes),
          ),
        ],
      ),
    ) ??
    false;

/// The bought goals, with what can still be recorded for each.
class DoneGoals extends StatelessWidget {
  const DoneGoals({
    super.key,
    required this.goals,
    required this.spent,
    required this.repository,
    required this.pageContext,
    required this.onTap,
  });

  final List<Goal> goals;

  /// The goals whose expense is recorded.
  final Set<int> spent;
  final GoalRepository repository;

  /// Outlives the rows.
  final BuildContext pageContext;
  final ValueChanged<Goal> onTap;

  Future<void> _reopen(Goal goal) async {
    final confirmed = await _ask(
      pageContext,
      'فروش یا خرجی که ثبت کرده‌ای پاک نمی‌شود.',
      yes: 'برگردان',
      no: 'انصراف',
    );
    if (confirmed) await repository.reopen(goal.id);
  }

  @override
  Widget build(BuildContext context) => AppListCard(
    children: [
      for (final goal in goals)
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              title: Text(goal.name),
              subtitle: Text(formatDate(goal.doneAt!)),
              onTap: () => onTap(goal),
            ),
            if (goal.salePending)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'فروش هنوز ثبت نشده',
                  style: TextStyle(color: context.palette.expense, fontSize: 12),
                ),
              ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: Wrap(
                children: [
                  if (goal.salePending) ...[
                    TextButton(
                      onPressed: () =>
                          recordSales(pageContext, repository, goal),
                      child: const Text('ثبت فروش'),
                    ),
                    TextButton(
                      onPressed: () => repository.settleSale(goal.id),
                      child: const Text('لازم نیست'),
                    ),
                  ],
                  if (!spent.contains(goal.id))
                    TextButton(
                      onPressed: () => Navigator.of(pageContext).push(
                        MaterialPageRoute(
                          builder: (_) => TransactionFormScreen(goal: goal),
                        ),
                      ),
                      child: const Text('ثبت خرج این خرید'),
                    ),
                  TextButton(
                    onPressed: () => _reopen(goal),
                    child: const Text('برگرداندن'),
                  ),
                ],
              ),
            ),
          ],
        ),
    ],
  );
}
