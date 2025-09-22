import 'package:flutter/material.dart';

class SafeIconData extends StatelessWidget {
  final IconData icon;
  final double size;
  final Color? color;

  const SafeIconData(this.icon, {super.key, this.size = 24.0, this.color});

  @override
  Widget build(BuildContext context) {
    try {
      return Icon(icon, size: size, color: color);
    } catch (e) {
      return Icon(Icons.star, size: size, color: color ?? Colors.amber);
    }
  }
}