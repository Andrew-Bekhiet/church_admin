extension SearchableText on String {
  String get withPlainAlef =>
      trim().toLowerCase().replaceAll(RegExp('أ|إ|آ'), 'ا');
}
