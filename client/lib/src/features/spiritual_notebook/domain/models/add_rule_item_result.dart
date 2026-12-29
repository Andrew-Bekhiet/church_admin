import 'package:church_admin/src/features/spiritual_notebook/domain/models/new_rule_item.dart';
import 'package:equatable/equatable.dart';

/// What the add sheet closes with.
sealed class AddRuleItemResult extends Equatable {
  @override
  List<Object?> get props => const [];

  const AddRuleItemResult();
}

final class AddNewItem extends AddRuleItemResult {
  final NewRuleItem item;

  @override
  List<Object?> get props => [item];

  const AddNewItem(this.item);
}

final class WriteQuestion extends AddRuleItemResult {
  const WriteQuestion();
}

final class WriteVerses extends AddRuleItemResult {
  const WriteVerses();
}
