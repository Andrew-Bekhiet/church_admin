/// Why a message a servant wrote (an encouragement, a rejection reason)
/// cannot be sent.
enum ServantMessageError {
  tooLong('الكلام أطول من المسموح');

  static String messageOf(ServantMessageError error) => error.message;

  final String message;

  const ServantMessageError(this.message);
}
