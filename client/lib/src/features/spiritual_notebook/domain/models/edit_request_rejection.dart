import 'package:equatable/equatable.dart';

/// The servant's «ارفض التعديل», with the reason the person will read.
class EditRequestRejection extends Equatable {
  /// Null: no reason given.
  final String? reason;

  @override
  List<Object?> get props => [reason];

  const EditRequestRejection({this.reason});
}
