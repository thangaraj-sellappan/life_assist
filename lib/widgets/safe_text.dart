import 'package:flutter/material.dart';

class SafeText extends StatelessWidget {
  final String text;
  final TextStyle? style;
  final TextAlign? textAlign;
  final TextOverflow? overflow;
  final int? maxLines;

  const SafeText(
    this.text, {
    super.key,
    this.style,
    this.textAlign,
    this.overflow,
    this.maxLines,
  });

  @override
  Widget build(BuildContext context) {
    try {
      return Text(
        text,
        style: style,
        textAlign: textAlign,
        overflow: overflow,
        maxLines: maxLines,
      );
    } catch (e) {
      // If there's an error rendering the text (e.g., invalid UTF-16),
      // return sanitized text
      return Text(
        text.replaceAll(RegExp(r'[\uD800-\uDBFF][\uDC00-\uDFFF]'), 'P'),
        style: style,
        textAlign: textAlign,
        overflow: overflow,
        maxLines: maxLines,
      );
    }
  }
}