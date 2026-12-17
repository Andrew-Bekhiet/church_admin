/// A drop of the day's water: one core item, full once it is done.
class ServantWaterDrop {
  final String label;
  final bool done;
  final String? sublabel;

  const ServantWaterDrop({
    required this.label,
    required this.done,
    this.sublabel,
  });
}
