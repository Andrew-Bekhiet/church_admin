enum VersesWay {
  split('قسّم إصحاح'),
  byDay('أحدد كل يوم');

  final String label;

  const VersesWay(this.label);
}
