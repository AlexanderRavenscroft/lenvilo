import 'package:flutter/material.dart';

class CurvedBackground extends StatelessWidget {
  final Color? color;
  final double height;

  const CurvedBackground({super.key, this.color, required this.height})
    : assert(height >= 0 && height < double.infinity);

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: SizedBox(
        width: double.infinity,
        height: height,
        child: ClipPath(
          clipBehavior: Clip.hardEdge,
          clipper: const _CurvedBackgroundClipper(),
          child: ColoredBox(
            color: color ?? Theme.of(context).colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

class _CurvedBackgroundClipper extends CustomClipper<Path> {
  const _CurvedBackgroundClipper();

  @override
  Path getClip(Size size) {
    final depth = (size.width * 0.03).clamp(0.0, size.height).toDouble();
    final edgeHeight = size.height - depth;

    return Path()
      ..lineTo(size.width, 0)
      ..lineTo(size.width, edgeHeight)
      ..quadraticBezierTo(size.width / 2, size.height + depth, 0, edgeHeight)
      ..close();
  }

  @override
  bool shouldReclip(_CurvedBackgroundClipper oldClipper) => false;
}
