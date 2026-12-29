import 'package:equatable/equatable.dart';

/// A rule an item comes from.
class RuleEntrySource extends Equatable {
  final String ruleInWords;

  /// None when the item has this source on all its days.
  final String? daysInWords;

  bool get namesDays => daysInWords != null;

  String get label => switch (daysInWords) {
    final days? => '$ruleInWords: $days',
    null => ruleInWords,
  };

  @override
  List<Object?> get props => [ruleInWords, daysInWords];

  const RuleEntrySource(this.ruleInWords, {this.daysInWords});
}
