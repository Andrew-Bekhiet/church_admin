extension ArabicSpelling on String {
  static const String comma = '،';
  static const String plainAlef = 'ا';

  static final RegExp alefVariants = RegExp('أ|إ|آ');

  /// What `package:timeago` puts before a duration in Arabic.
  static const String timeagoPrefix = 'منذ ';

  static final RegExp _article = RegExp('^ال');
  static final RegExp _alefVariants = RegExp('[أإآ]');

  String get withPlainAlef => replaceAll(_alefVariants, 'ا');

  /// The word as it is written behind «ل», which swallows the article's alef.
  String get behindLam => replaceFirst(_article, 'ل');
}
