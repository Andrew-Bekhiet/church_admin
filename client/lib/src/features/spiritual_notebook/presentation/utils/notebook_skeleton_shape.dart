enum NotebookSkeletonShape {
  notebook([
    (columns: 1, height: 200),
    (columns: 7, height: 44),
    (columns: 3, height: 96),
    (columns: 1, height: 56),
    (columns: 1, height: 56),
    (columns: 1, height: 56),
  ]),

  rule([
    (columns: 1, height: 72),
    (columns: 4, height: 84),
    (columns: 4, height: 84),
    (columns: 2, height: 84),
    (columns: 1, height: 72),
  ]),

  member([
    (columns: 1, height: 132),
    (columns: 3, height: 72),
    (columns: 1, height: 112),
    (columns: 1, height: 72),
    (columns: 1, height: 72),
  ]),

  library([
    (columns: 3, height: 72),
    (columns: 1, height: 72),
    (columns: 1, height: 72),
    (columns: 1, height: 72),
    (columns: 1, height: 72),
  ]),

  figures([(columns: 3, height: 96)]),

  /// The card of a member's last answers.
  answers([(columns: 1, height: 112)]),

  /// Today's card on the home.
  today([(columns: 1, height: 220)]),

  /// The figures line of the home's class card: two lines of text high.
  classFigures([(columns: 3, height: 46)], growsWithText: true),

  cards([
    (columns: 1, height: 112),
    (columns: 1, height: 112),
    (columns: 1, height: 112),
    (columns: 1, height: 112),
  ]),

  rows([
    (columns: 1, height: 60),
    (columns: 1, height: 60),
    (columns: 1, height: 60),
    (columns: 1, height: 60),
    (columns: 1, height: 60),
    (columns: 1, height: 60),
  ]),

  section([
    (columns: 1, height: 32),
    (columns: 3, height: 84),
  ]),

  grid([
    (columns: 3, height: 112),
    (columns: 3, height: 112),
    (columns: 3, height: 112),
  ]);

  final List<({int columns, double height})> blockRows;

  /// Whether the blocks stand for text, and are taller with larger text.
  final bool growsWithText;

  const NotebookSkeletonShape(this.blockRows, {this.growsWithText = false});
}
