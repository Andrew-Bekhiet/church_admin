enum NotebookSkeletonShape {
  notebook([
    (count: 1, height: 200),
    (count: 7, height: 44),
    (count: 3, height: 96),
    (count: 1, height: 56),
    (count: 1, height: 56),
    (count: 1, height: 56),
  ]),

  rule([
    (count: 1, height: 72),
    (count: 4, height: 84),
    (count: 4, height: 84),
    (count: 2, height: 84),
    (count: 1, height: 72),
  ]),

  person([
    (count: 1, height: 132),
    (count: 3, height: 72),
    (count: 1, height: 112),
    (count: 1, height: 72),
    (count: 1, height: 72),
  ]),

  library([
    (count: 3, height: 72),
    (count: 1, height: 72),
    (count: 1, height: 72),
    (count: 1, height: 72),
    (count: 1, height: 72),
  ]),

  figures([(count: 3, height: 96)]),

  cards([
    (count: 1, height: 112),
    (count: 1, height: 112),
    (count: 1, height: 112),
    (count: 1, height: 112),
  ]),

  rows([
    (count: 1, height: 60),
    (count: 1, height: 60),
    (count: 1, height: 60),
    (count: 1, height: 60),
    (count: 1, height: 60),
    (count: 1, height: 60),
  ]),

  grid([
    (count: 3, height: 112),
    (count: 3, height: 112),
    (count: 3, height: 112),
  ]);

  final List<({int count, double height})> blockRows;

  const NotebookSkeletonShape(this.blockRows);
}
