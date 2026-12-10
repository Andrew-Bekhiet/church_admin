import 'package:equatable/equatable.dart';

class LeaderboardRules extends Equatable {
  final int mark;
  final int completeDay;
  final int finishedBook;

  @override
  List<Object?> get props => [mark, completeDay, finishedBook];

  const LeaderboardRules({
    required this.mark,
    required this.completeDay,
    required this.finishedBook,
  });

  factory LeaderboardRules.fromJson(Map<String, dynamic> json) =>
      LeaderboardRules(
        mark: (json['mark'] as num?)?.toInt() ?? 1,
        completeDay: (json['complete_day'] as num?)?.toInt() ?? 2,
        finishedBook: (json['finished_book'] as num?)?.toInt() ?? 10,
      );
}
