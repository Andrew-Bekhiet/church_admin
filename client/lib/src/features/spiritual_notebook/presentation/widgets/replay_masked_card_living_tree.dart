import 'package:church_admin/src/core/widgets/session_replay_mask.dart';
import 'package:flutter/widgets.dart';
import 'package:khen_efi_tree/khen_efi_tree.dart';

class ReplayMaskedCardLivingTree extends StatelessWidget {
  final TreeInput input;
  final TreeController? controller;
  final bool labels;
  final TextStyle labelStyle;

  const ReplayMaskedCardLivingTree({
    required this.input,
    this.labels = true,
    this.labelStyle = LivingTree.defaultLabelStyle,
    this.controller,
    super.key,
  });

  @override
  Widget build(BuildContext context) => SessionReplayMask(
    child: LivingTree.fromInput(
      input: input,
      frame: TreeFrame.card,
      controller: controller,
      labels: labels,
      labelStyle: labelStyle,
    ),
  );
}
