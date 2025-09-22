import 'package:flutter/material.dart';

class ThumbsButtons extends StatelessWidget {
  const ThumbsButtons({
    super.key,
    required this.completed,
    required this.onThumbsUp,
    required this.onThumbsDown,
    this.hasInteracted = true,
  });

  final bool completed;
  final VoidCallback onThumbsUp;
  final VoidCallback onThumbsDown;
  final bool hasInteracted;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        InkWell(
          onTap: onThumbsDown,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.thumb_down,
              color: (hasInteracted && !completed) ? Colors.red : Colors.black38,
              size: 20,
            ),
          ),
        ),
        const SizedBox(width: 8),
        InkWell(
          onTap: onThumbsUp,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 40,
            height: 40,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.transparent,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              Icons.thumb_up,
              color: completed ? Colors.green : Colors.black38,
              size: 20,
            ),
          ),
        ),
      ],
    );
  }
}