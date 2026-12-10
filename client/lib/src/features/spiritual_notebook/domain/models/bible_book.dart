import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

/// A book of the Bible a reading can take (`GET /v1/bible/books`).
class BibleBook extends Equatable {
  /// The code a reading names it by, such as `ACT`.
  final String code;
  final String name;
  final int chapters;
  final BibleTestament testament;

  @override
  List<Object?> get props => [code, name, chapters, testament];

  const BibleBook({
    required this.code,
    required this.name,
    required this.chapters,
    required this.testament,
  });

  factory BibleBook.fromJson(Map<String, dynamic> json) => BibleBook(
    code: json['code']?.toString() ?? '',
    name: json['name']?.toString() ?? '',
    chapters: (json['chapters'] as num?)?.toInt() ?? 1,
    testament: BibleTestament.fromWire(json['testament']?.toString()),
  );
}
