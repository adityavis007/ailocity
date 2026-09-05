import 'package:flutter/material.dart';

class DottedDivider extends StatelessWidget {
  const DottedDivider({super.key});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: List.generate(30, (index) => Expanded(
        child: Container(
          color: index % 2 == 0 ? Colors.grey.withOpacity(0.2) : Colors.transparent,
          height: 1,
        ),
      )),
    );
  }
}
