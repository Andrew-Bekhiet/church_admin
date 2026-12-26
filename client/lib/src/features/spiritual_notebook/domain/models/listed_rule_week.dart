import 'package:church_admin/church_admin.dart';
import 'package:collection/collection.dart';
import 'package:equatable/equatable.dart';

class ListedRuleWeek extends Equatable {
  /// Each item once, those taken out of the week included.
  final List<RuleItem> items;

  /// What the edits are made on, so an item put back is as it was there.
  final RuleWeek weekAsRead;
  final RuleEdits edits;

  RuleWeek get week => edits.applyTo(weekAsRead);

  @override
  List<Object?> get props => [items, weekAsRead, edits];

  const ListedRuleWeek(
    this.weekAsRead, {
    required this.items,
    this.edits = const RuleEdits(),
  });

  ListedRuleWeek.of(RuleWeek week)
    : this(week, items: [for (final grouped in week.items) grouped.first]);

  ListedRuleWeek withEdit(RuleItem item, RuleItemEdit edit) => ListedRuleWeek(
    weekAsRead,
    items: [...items, if (items.none((held) => held.key == item.key)) item],
    edits: edits.withEdit(item, edit, saved: weekAsRead),
  );
}
