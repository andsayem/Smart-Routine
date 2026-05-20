import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/theme_provider.dart';

class GlassmorphicContainer extends StatelessWidget {
  final Widget child;
  final double borderRadius;
  final double blur;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double? width;
  final double? height;
  final List<Color>? customGradient;
  final bool hasGlow;

  const GlassmorphicContainer({
    super.key,
    required this.child,
    this.borderRadius = 24.0,
    this.blur = 15.0,
    this.padding,
    this.margin,
    this.width,
    this.height,
    this.customGradient,
    this.hasGlow = false,
  });

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final borderCol = themeProvider.glassBorder;
    final grad = customGradient ?? themeProvider.cardGradient;

    return Container(
      width: width,
      height: height,
      margin: margin,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(borderRadius),
        boxShadow: [
          // Soft ambient dark shadow
          BoxShadow(
            color: Colors.black.withOpacity(themeProvider.isDarkMode ? 0.25 : 0.05),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
          // Ambient neon glow shadow (if requested)
          if (hasGlow)
            BoxShadow(
              color: themeProvider.borderGlowColor.withOpacity(0.4),
              blurRadius: 30,
              spreadRadius: -5,
              offset: const Offset(0, 10),
            ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blur, sigmaY: blur),
          child: Container(
            padding: padding ?? const EdgeInsets.all(20.0),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(borderRadius),
              border: Border.all(
                width: 1.5,
                color: borderCol,
              ),
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: grad,
              ),
            ),
            child: child,
          ),
        ),
      ),
    );
  }
}
