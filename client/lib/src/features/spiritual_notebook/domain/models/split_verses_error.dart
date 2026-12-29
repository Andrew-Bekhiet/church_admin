enum SplitVersesError {
  chapterOutside,
  perDayOutside,
  noDay,
  messageTooLong,
  messageUnreadable;

  static const int maxPerDay = 50;
  static const int maxMessageLength = 200;
}
