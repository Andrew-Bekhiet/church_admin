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

  const NotebookSkeletonShape(this.blockRows);
}
