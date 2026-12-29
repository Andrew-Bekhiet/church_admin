extension ArabicSpelling on String {
  static const List<String> alphabet = [
    'ا',
    'ب',
    'ت',
    'ث',
    'ج',
    'ح',
    'خ',
    'د',
    'ذ',
    'ر',
    'ز',
    'س',
    'ش',
    'ص',
    'ض',
    'ط',
    'ظ',
    'ع',
    'غ',
    'ف',
    'ق',
    'ك',
    'ل',
    'م',
    'ن',
    'ه',
    'و',
    'ي',
  ];
  static const String comma = '،';
  static const String plainAlef = 'ا';

  static final RegExp alefVariants = RegExp('أ|إ|آ');

  /// What `package:timeago` puts before a duration in Arabic.
  static const String timeagoPrefix = 'منذ ';

  static final RegExp _article = RegExp('^ال');

  String get withPlainLetters => replaceAll(
    alefVariants,
    plainAlef,
  ).replaceAll('ة', 'ه').replaceAll('ى', 'ي');

  /// The word as it is written behind «ل», which swallows the article's alef.
  String get behindLam => replaceFirst(_article, 'ل');
}
