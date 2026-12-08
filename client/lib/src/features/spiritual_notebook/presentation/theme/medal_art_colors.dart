import 'package:equatable/equatable.dart';
import 'package:material_ui/material_ui.dart';

/// The two colours of a medal's art: its disc and its ribbon.
class MedalArtColors extends Equatable {
  final Color disc;
  final Color ribbon;

  @override
  List<Object?> get props => [disc, ribbon];

  const MedalArtColors({required this.disc, required this.ribbon});
}
