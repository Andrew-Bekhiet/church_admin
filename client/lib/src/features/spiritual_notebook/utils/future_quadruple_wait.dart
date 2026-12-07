extension FutureQuadrupleWait<First, Second, Third, Fourth>
    on (Future<First>, Future<Second>, Future<Third>, Future<Fourth>) {
  /// Waits for all four, failing with the first error rather than a
  /// `ParallelWaitError`.
  Future<(First, Second, Third, Fourth)> waitRethrowingFirstError() async {
    final (first, second, third, fourth) = this;
    final results = await Future.wait<Object?>([first, second, third, fourth]);

    return (
      results.first as First,
      results[1] as Second,
      results[2] as Third,
      results[3] as Fourth,
    );
  }
}
