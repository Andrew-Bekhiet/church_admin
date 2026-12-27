class ArabicLiterals {
  // expect_lint: avoid_arabic_literals
  final String label = 'مرحبا';

  String greet(String name) =>
      // expect_lint: avoid_arabic_literals
      'مرحبا $name';

  String latin() => 'hello';

  String digits() => '١٢٣';
}
