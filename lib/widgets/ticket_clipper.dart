import 'package:flutter/material.dart';

class TicketClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    Path path = Path();
    path.lineTo(0, size.height / 2 - 10);
    path.arcToPoint(
      Offset(0, size.height / 2 + 10),
      radius: const Radius.circular(10),
      clockwise: false,
    );
    path.lineTo(0, size.height);
    path.lineTo(size.width, size.height);
    path.lineTo(size.width, size.height / 2 + 10);
    path.arcToPoint(
      Offset(size.width, size.height / 2 - 10),
      radius: const Radius.circular(10),
      clockwise: false,
    );
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
