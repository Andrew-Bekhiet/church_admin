/// Which answer a draft on the phone is for.
class AnswerDraftId {
  final String profileId;
  final String day;
  final String itemKey;

  const AnswerDraftId({
    required this.profileId,
    required this.day,
    required this.itemKey,
  });
}
