/// Why a class's or service's rule cannot be saved as it is.
enum GroupRuleDraftProblem {
  /// No day has an item.
  noItems('ضيف بند واحد على الأقل'),

  /// The last day comes before the first.
  endsBeforeStart('آخر يوم مينفعش يكون قبل أول يوم');

  final String message;

  const GroupRuleDraftProblem(this.message);
}
