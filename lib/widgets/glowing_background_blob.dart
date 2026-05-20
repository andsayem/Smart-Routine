import 'package:flutter/material.dart';

class GlowingBackgroundBlob extends StatelessWidget {
  final double width;
  final double height;
  final Color color;
  final double blurRadius;
  final double spreadRadius;

  const GlowingBackgroundBlob({
    super.key,
    required this.width,
    required this.height,
    required this.color,
    this.blurRadius = 100.0,
    this.spreadRadius = 20.0,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.transparent,
        boxShadow: [
          BoxShadow(
            color: color,
            blurRadius: blurRadius,
            spreadRadius: spreadRadius,
          ),
        ],
      ),
    );
  }
}
