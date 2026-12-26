enum WholeScope {
  service(servantsLabel: 'خدام كل السنوات'),
  group(servantsLabel: 'خدام المجموعة');

  final String servantsLabel;

  const WholeScope({required this.servantsLabel});
}
