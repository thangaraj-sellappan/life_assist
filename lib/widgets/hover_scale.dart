import 'package:flutter/material.dart';

class HoverScale extends StatefulWidget {
  const HoverScale({super.key, required this.child});

  final Widget child;

  @override
  State<HoverScale> createState() => _HoverScaleState();
}

class _HoverScaleState extends State<HoverScale> {
  bool _hovering = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _hovering = true),
      onExit: (_) => setState(() => _hovering = false),
      child: AnimatedScale(
        duration: const Duration(milliseconds: 150),
        scale: _hovering ? 1.02 : 1.0,
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}