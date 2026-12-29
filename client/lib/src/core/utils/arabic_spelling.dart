extension ArabicSpelling on String {
  static const String comma = '،';
  static const String plainAlef = 'ا';

  static final RegExp alefVariants = RegExp('أ|إ|آ');

  /// What `package:timeago` puts before a duration in Arabic.
  static const String timeagoPrefix = 'منذ ';
}
