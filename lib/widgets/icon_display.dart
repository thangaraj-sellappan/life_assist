import 'package:flutter/material.dart';

class IconDisplay extends StatelessWidget {
  final String? icon;
  final double size;
  final Color? backgroundColor;
  final double? borderRadius;

  const IconDisplay({
    super.key,
    this.icon,
    this.size = 24.0,
    this.backgroundColor,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final displayIcon = (icon?.isEmpty ?? true) ? '💪' : icon!;
    
    return Container(
      width: size + 8,
      height: size + 8,
      decoration: BoxDecoration(
        color: backgroundColor ?? Colors.transparent,
        borderRadius: BorderRadius.circular(borderRadius ?? 8),
      ),
      child: Center(
        child: Text(
          displayIcon,
          style: TextStyle(fontSize: size),
        ),
      ),
    );
  }
}