extension FutureTripleWait<First, Second, Third>
    on (Future<First>, Future<Second>, Future<Third>) {
  /// Waits for all three, failing with the first error rather than a
  /// `ParallelWaitError`.
  Future<(First, Second, Third)> waitRethrowingFirstError() async {
    final (first, second, third) = this;
    final results = await Future.wait<Object?>([first, second, third]);

    return (results.first as First, results[1] as Second, results[2] as Third);
  }
}
