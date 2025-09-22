import 'package:flutter/material.dart';

class EmojiUtil {
  static IconData? tryParseIconData(int? codePoint) {
    if (codePoint == null) return null;
    try {
      return IconData(codePoint, fontFamily: 'MaterialIcons');
    } catch (e) {
      return Icons.star;
    }
  }

  static String tryParseEmoji(int? codePoint) {
    if (codePoint == null) return '⭐'; // Default emoji
    try {
      return String.fromCharCode(codePoint);
    } catch (e) {
      return '⭐'; // Fallback emoji
    }
  }

  static String sanitizeEmoji(String? emoji) {
    if (emoji == null || emoji.isEmpty) return '⭐';
    try {
      // Test if the emoji is valid UTF-16
      emoji.runes.toList();
      return emoji;
    } catch (e) {
      return '⭐';
    }
  }

  static Widget buildSafeIcon(
    int? iconCode, {
    double size = 24.0,
    Color? color,
  }) {
    if (iconCode == null) return Icon(Icons.star, size: size, color: color);
    try {
      final iconData = IconData(iconCode, fontFamily: 'MaterialIcons');
      return Icon(iconData, size: size, color: color);
    } catch (e) {
      return Icon(Icons.star, size: size, color: color);
    }
  }

  static String sanitizeText(String? text) {
    if (text == null || text.isEmpty) return '';
    try {
      // Test if the text is valid UTF-16
      text.runes.toList();
      return text;
    } catch (e) {
      // Remove invalid UTF-16 characters
      return text.replaceAll(RegExp(r'[\uD800-\uDBFF][\uDC00-\uDFFF]'), '');
    }
  }
}
