/// What a new version of a class's or service's rule does to its last day
/// (`ends_on` of `PUT /v1/cohorts/{id}/rules/{ruleId}`).
sealed class EndsOnChange {
  const EndsOnChange();

  /// From the last day [before] to [after]; none is an open rule.
  factory EndsOnChange.between(String? before, String? after) {
    if (before == after) return const KeepEndsOn();

    return after == null ? const ClearEndsOn() : SetEndsOn(after);
  }

  /// The `ends_on` entry of the body, or none.
  Map<String, dynamic> toWriteJson();
}

/// Keeps the rule's last day: no `ends_on` is sent.
class KeepEndsOn extends EndsOnChange {
  const KeepEndsOn();

  @override
  Map<String, dynamic> toWriteJson() => const {};
}

/// Makes a dated rule open again: `ends_on: null`.
class ClearEndsOn extends EndsOnChange {
  const ClearEndsOn();

  @override
  Map<String, dynamic> toWriteJson() => const {'ends_on': null};
}

/// Moves the rule's last day to [date] (`YYYY-MM-DD`).
class SetEndsOn extends EndsOnChange {
  final String date;

  const SetEndsOn(this.date);

  @override
  Map<String, dynamic> toWriteJson() => {'ends_on': date};
}
