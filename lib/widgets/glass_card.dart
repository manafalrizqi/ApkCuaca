import 'package:flutter/material.dart';
import 'package:glassmorphism/glassmorphism.dart';

/// Configurable Glassmorphic container with rounded corners and background blur.
class GlassCard extends StatelessWidget {
  final Widget child;
  final double? width;
  final double? height;
  final double borderRadius;
  final double blur;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;

  const GlassCard({
    super.key,
    required this.child,
    this.width,
    this.height,
    this.borderRadius = 30.0,
    this.blur = 15.0,
    this.padding,
    this.margin,
  });

  @override
  Widget build(BuildContext context) {
    // Determine screen height/width if not explicitly provided for sizing
    final displayWidth = width ?? double.infinity;
    
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final bgColors = isDark 
        ? [Colors.white.withValues(alpha: 0.12), Colors.white.withValues(alpha: 0.04)]
        : [Colors.white.withValues(alpha: 0.35), Colors.white.withValues(alpha: 0.1)];
        
    final borderColors = isDark
        ? [Colors.white.withValues(alpha: 0.25), Colors.white.withValues(alpha: 0.05)]
        : [Colors.white.withValues(alpha: 0.55), Colors.white.withValues(alpha: 0.15)];

    return Container(
      margin: margin,
      child: GlassmorphicContainer(
        width: displayWidth,
        height: height ?? 200, // Safe default height if not specified
        borderRadius: borderRadius,
        blur: blur,
        alignment: Alignment.center,
        border: 1.0,
        linearGradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: bgColors,
          stops: const [0.1, 1.0],
        ),
        borderGradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: borderColors,
        ),
        child: Padding(
          padding: padding ?? const EdgeInsets.all(20.0),
          child: child,
        ),
      ),
    );
  }
}
