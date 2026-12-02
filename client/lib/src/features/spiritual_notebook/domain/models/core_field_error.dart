import 'package:equatable/equatable.dart';

class CoreFieldError extends Equatable {
  final String field;
  final List<String> problems;

  @override
  List<Object?> get props => [field, problems];

  const CoreFieldError({
    required this.field,
    required this.problems,
  });

  factory CoreFieldError.fromJson(Map<String, dynamic> json) {
    final rawProblems = json['problems'];

    return CoreFieldError(
      field: json['field']?.toString() ?? '',
      problems: rawProblems is List
          ? rawProblems.map((e) => e.toString()).toList()
          : const [],
    );
  }
}
