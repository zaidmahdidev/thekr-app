/// A run of a tafsir's text: commentary, or words of the Quran it quotes.
typedef MushafTafsirRun = ({String text, bool quran});

/// Finds the Quran a tafsir quotes. The books mark it `{ … }` (as-Sa'di and
/// most others) or `﴿ … ﴾`; parentheses and square brackets are left alone,
/// as the books also use them for their own asides.
class MushafTafsirQuotes {
  MushafTafsirQuotes._();

  static final RegExp _quote = RegExp(r'\{([^{}]+)\}|﴿([^﴿﴾]+)﴾');

  static List<MushafTafsirRun> split(String text) {
    final runs = <MushafTafsirRun>[];
    var at = 0;
    for (final m in _quote.allMatches(text)) {
      final words = (m.group(1) ?? m.group(2) ?? '').trim();
      if (words.isEmpty) continue;
      if (m.start > at)
        runs.add((text: text.substring(at, m.start), quran: false));
      runs.add((text: words, quran: true));
      at = m.end;
    }
    if (at < text.length) runs.add((text: text.substring(at), quran: false));
    return runs;
  }

  /// The text to copy or share: the quotes between ﴿ ﴾ too.
  static String plain(String text) => text.replaceAllMapped(
    _quote,
    (m) => '﴿${(m.group(1) ?? m.group(2) ?? '').trim()}﴾',
  );
}
