/// A prayer of the day as its button shows it.
class ServantPrayer {
  final String id;
  final String label;
  final bool done;

  /// Who put it in the day («من أبونا»), when a rule from above did.
  final String? note;

  const ServantPrayer({
    required this.id,
    required this.label,
    required this.done,
    this.note,
  });
}
