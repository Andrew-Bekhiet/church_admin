/// What a new version of a class's or service's rule does to its last day
/// (`ends_on` of `PUT /v1/cohorts/{id}/rules/{ruleId}`).
sealed class EndsOnChange {
  const EndsOnChange();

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
