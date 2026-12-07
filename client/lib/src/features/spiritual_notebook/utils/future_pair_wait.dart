extension FuturePairWait<A, B> on (Future<A>, Future<B>) {
  Future<(A, B)> waitRethrowingFirstError() async {
    final (first, second) = this;
    final results = await Future.wait<Object?>([first, second]);

    return (results.first as A, results.last as B);
  }
}
