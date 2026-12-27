class Closures {
  final void Function()? onTap;

  void Function()? get action => onTap;

  const Closures(this.onTap);

  int Function() sender(int typed) =>
      // expect_lint: avoid_returning_closures
      () => typed;

  int send(int typed) => typed;

  List<int> sendAll(List<int> typed) => typed.map((x) => send(x)).toList();
}
