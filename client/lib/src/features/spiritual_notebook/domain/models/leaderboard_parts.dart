import 'package:equatable/equatable.dart';

class LeaderboardParts extends Equatable {
  final int itemsDone;
  final int itemsPoints;
  final int completeDays;
  final int completeDaysPoints;
  final int books;
  final int booksPoints;

  @override
  List<Object?> get props => [
    itemsDone,
    itemsPoints,
    completeDays,
    completeDaysPoints,
    books,
    booksPoints,
  ];

  const LeaderboardParts({
    required this.itemsDone,
    required this.itemsPoints,
    required this.completeDays,
    required this.completeDaysPoints,
    required this.books,
    required this.booksPoints,
  });

  factory LeaderboardParts.fromJson(Map<String, dynamic> json) =>
      LeaderboardParts(
        itemsDone: (json['items_done'] as num?)?.toInt() ?? 0,
        itemsPoints: (json['items_points'] as num?)?.toInt() ?? 0,
        completeDays: (json['complete_days'] as num?)?.toInt() ?? 0,
        completeDaysPoints:
            (json['complete_days_points'] as num?)?.toInt() ?? 0,
        books: (json['books'] as num?)?.toInt() ?? 0,
        booksPoints: (json['books_points'] as num?)?.toInt() ?? 0,
      );
}
