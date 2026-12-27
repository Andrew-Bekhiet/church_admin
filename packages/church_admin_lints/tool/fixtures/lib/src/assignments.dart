class Assignments {
  int? last;

  int takes(int value, {int? other}) => value + (other ?? 0);

  void run() {
    // expect_lint: avoid_assignment_in_argument
    takes(last = 1);
    // expect_lint: avoid_assignment_in_argument
    takes(1, other: last = 2);
    // expect_lint: avoid_assignment_in_argument
    takes((last = 3));
    last = 4;
    takes(last ?? 0);
    final values = [last = 5];
    print(values);
  }
}
