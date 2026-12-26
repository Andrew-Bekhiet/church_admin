import 'package:church_admin/church_admin.dart';
import 'package:equatable/equatable.dart';

final class PunchRecording extends Equatable {
  final bool ofServants;
  final bool ofCommunion;
  final int weekday;
  final PunchWindow window;

  @override
  List<Object?> get props => [ofServants, ofCommunion, weekday, window];

  const PunchRecording({
    required this.ofServants,
    required this.ofCommunion,
    required this.weekday,
    required this.window,
  });
}
