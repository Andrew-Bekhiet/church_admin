/// Why a book the priest filled in cannot be added yet.
enum AddBookError {
  titleMissing('اكتب عنوان الكتاب'),
  driveUrlInvalid('اكتب لينك ملف من جوجل درايف (https)'),
  pagesInvalid('اكتب عدد صفحات من ١ لـ ١٠٠٠٠');

  static String messageOf(AddBookError error) => error.message;

  final String message;

  const AddBookError(this.message);
}
