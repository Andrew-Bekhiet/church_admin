/// A stage a library book can be limited to (`stages`); no stage means the
/// whole church.
enum LibraryStage {
  primary('primary'),
  prep('prep'),
  secondary('secondary'),
  university('university'),
  servant('servant');

  final String wireName;

  const LibraryStage(this.wireName);
}
