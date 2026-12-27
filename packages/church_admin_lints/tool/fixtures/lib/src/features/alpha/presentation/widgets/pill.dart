import 'package:flutter/widgets.dart';

class Pill extends StatelessWidget {
  const Pill({super.key});

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Container(
        decoration: BoxDecoration(
          // expect_lint: prefer_stadium_border
          borderRadius: BorderRadius.circular(999),
        ),
      ),
      Container(
        decoration: const BoxDecoration(
          // expect_lint: prefer_stadium_border
          borderRadius: BorderRadius.all(Radius.circular(100.0)),
        ),
      ),
      Container(
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(8)),
      ),
      Container(
        decoration: BoxDecoration(
          // expect_lint: prefer_stadium_border
          borderRadius: BorderRadius.all(Radius.circular(500)),
        ),
      ),
    ],
  );
}
