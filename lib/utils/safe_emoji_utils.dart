String safeEmoji(String text, String fallback) {
  try {
    // Test if the text is valid UTF-16
    text.runes.toList();
    return text;
  } catch (e) {
    return fallback;
  }
}