import 'dart:ui';

/// One tajweed colour of the Mushaf and what it means, for the guide that
/// teaches the reader to recognise the colours.
class MushafTajweedRule {
  /// Its colour on the page (the same on light and dark pages).
  final Color color;

  /// Name on the guide's chip, a word or two.
  final String short;
  final String title;

  /// One plain sentence.
  final String hint;

  /// Real words showing the colour: verse and its word numbers (from, to).
  final ({int surah, int ayah, int from, int to}) example;

  const MushafTajweedRule({
    required this.color,
    required this.short,
    required this.title,
    required this.hint,
    required this.example,
  });
}
