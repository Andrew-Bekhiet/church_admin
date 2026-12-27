class Box {
  List<int> items = [];

  void lock() {}
}

class CascadeExamples {
  Box field = Box()..lock();
  Box? assigned;

  Box get fresh => Box()..lock();

  Box takes(Box box) => box;

  void run(bool bar, Box? abc, Box def, Box? given) {
    // dart format off
    // expect_lint: avoid_nested_cascade
    final foo = bar ? def : (abc ?? def..lock());
    // dart format on
    // expect_lint: avoid_nested_cascade
    final paren = bar ? abc : (Box()..lock());
    // expect_lint: avoid_nested_cascade
    final areas = given ?? (Box()..lock());
    // expect_lint: avoid_nested_cascade
    final items = (Box()..lock()).items;
    // expect_lint: avoid_nested_cascade
    final maybe = bar ? takes(Box()..lock()) : null;
    // expect_lint: avoid_nested_cascade
    final isBox = (Box()..lock()) is Box;
    final box = Box()..lock();
    takes(Box()..lock());
    assigned = Box()..lock();
    final list = [Box()..lock(), if (bar) Box()..lock()];
    final map = {'a': Box()..lock()};
    print([foo, paren, areas, items, maybe, isBox, box, list, map]);
  }
}
