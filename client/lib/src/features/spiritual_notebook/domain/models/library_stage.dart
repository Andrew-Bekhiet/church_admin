/// A stage a library book can be limited to (`stages`); no stage means the
/// whole church.
enum LibraryStage {
  primary('primary', 'ابتدائي'),
  prep('prep', 'إعدادي'),
  secondary('secondary', 'ثانوي'),
  university('university', 'جامعة'),
  servant('servant', 'خدام');

  final String wireName;
  final String label;

  const LibraryStage(this.wireName, this.label);
}
