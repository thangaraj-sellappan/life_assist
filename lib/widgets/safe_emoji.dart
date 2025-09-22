import 'package:flutter/material.dart';
import '../utils/emoji_util.dart';

class SafeEmoji extends StatelessWidget {
  final String emoji;
  final double size;

  const SafeEmoji(this.emoji, {super.key, this.size = 24.0});

  @override
  Widget build(BuildContext context) {
    return Text(
      EmojiUtil.sanitizeEmoji(emoji),
      style: TextStyle(fontSize: size),
    );
  }
}