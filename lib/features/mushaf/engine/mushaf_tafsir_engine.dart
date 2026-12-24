import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:quran_library/quran_library.dart';

/// A tafsir book the reader can show under a verse.
@immutable
class MushafTafsirSource {
  /// Stable id (the file name), used to remember the user's choices.
  final String id;

  /// Short title ("تفسير السعدي").
  final String name;

  /// Full book title ("تيسير الكريم الرحمن").
  final String book;

  /// Position in the library's list, used to download it.
  final int libraryIndex;

  /// Names the library may save the book under (it depends on the book's
  /// format: `<file>.json` for some, the database name for others).
  final List<String> fileNames;

  final bool isDownloaded;

  /// Shipped inside the app (no download, cannot be removed).
  final bool isBundled;

  /// App asset holding a bundled book that is not the library's own.
  final String? asset;

  /// A book of word meanings (as-Siraj): each line is «word: meaning».
  final bool wordMeanings;

  /// A book of the reasons of revelation (al-Wahidi): narrations with
  /// their chains of narrators.
  final bool reasons;

  const MushafTafsirSource({
    required this.id,
    required this.name,
    required this.book,
    required this.libraryIndex,
    required this.fileNames,
    required this.isDownloaded,
    required this.isBundled,
    this.asset,
    this.wordMeanings = false,
    this.reasons = false,
  });

  @override
  bool operator ==(Object other) =>
      other is MushafTafsirSource &&
      other.id == id &&
      other.isDownloaded == isDownloaded;

  @override
  int get hashCode => Object.hash(id, isDownloaded);
}

/// Tafsir text, from the books `quran_library` downloads.
///
/// The library keeps a single tafsir in memory and scans it for each verse.
/// The reader shows several books at once and moves verse by verse, so each
/// book is read here once, decoded in a background isolate into a direct
/// verse → text table, and kept for the session.
class MushafTafsirEngine {
  MushafTafsirEngine._();

  /// File of the tafsir that ships with the library.
  static const _bundledFile = 'saadi.json.gz';

  static final Map<String, Future<Map<int, String>>> _books = {};

  static final RegExp _arabic = RegExp('[؀-ۿ]');

  /// Folder the library downloads books into; set by [init].
  static String? _docs;

  /// Reads where downloaded books live, so [sources] can check the files
  /// themselves (the library's own flag misses books saved as `.json`).
  static Future<void> init() async {
    _docs ??= (await getApplicationDocumentsDirectory()).path;
  }

  static bool _onDisk(List<String> names) {
    final docs = _docs;
    if (docs == null) return false;
    return names.any((n) => File('$docs/$n').existsSync());
  }

  /// As-Siraj fi Bayan Gharib al-Quran (Dr. Muhammad al-Khudairi): the
  /// meanings of the uncommon words of each verse, short and plain. Ships
  /// with the app (from Quranpedia, the encyclopedia of Osoul Center).
  static const siraj = MushafTafsirSource(
    id: 'siraj',
    name: 'السراج',
    book: 'السراج في بيان غريب القرآن · د. محمد الخضيري',
    libraryIndex: -1,
    fileNames: [],
    isDownloaded: true,
    isBundled: true,
    asset: 'packages/quran_library/assets/data/siraj.json.gz',
    wordMeanings: true,
  );

  /// Asbab al-Nuzul of al-Wahidi: what is narrated of the occasions on
  /// which verses came down, with its chains. Ships with the app (from
  /// Quranpedia). Its narrations are not all sound, and the reader says so.
  static const asbab = MushafTafsirSource(
    id: 'asbab',
    name: 'أسباب النزول',
    book: 'أسباب نزول القرآن · الواحدي',
    libraryIndex: -1,
    fileNames: [],
    isDownloaded: true,
    isBundled: true,
    asset: 'packages/quran_library/assets/data/asbab_wahidi.json.gz',
    reasons: true,
  );

  static List<MushafTafsirSource> sources() {
    try {
      final lib = QuranLibrary();
      final all = lib.tafsirAndTraslationsCollection;
      final books = [
        for (var i = 0; i < all.length; i++)
          // The library labels some Arabic tafsirs as "translations"
          // because their files use another layout; an Arabic name is what
          // makes a book belong here.
          if (_arabic.hasMatch(all[i].name))
            MushafTafsirSource(
              id: all[i].databaseName,
              name: all[i].name,
              book: all[i].bookName,
              libraryIndex: i,
              fileNames: ['${all[i].fileName}.json', all[i].databaseName],
              isBundled: all[i].databaseName == _bundledFile,
              isDownloaded:
                  all[i].databaseName == _bundledFile ||
                  lib.getTafsirDownloaded(i) ||
                  _onDisk(['${all[i].fileName}.json', all[i].databaseName]),
            ),
      ];
      // As-Siraj right after al-Sa'di, which stays the default book.
      final saadi = books.indexWhere((b) => b.isBundled);
      return books..insertAll(saadi + 1, [siraj, asbab]);
    } catch (e) {
      debugPrint('MushafTafsirEngine.sources failed: $e');
      return const [];
    }
  }

  /// Key of a verse in a book table.
  static int _key(int surah, int ayah) => surah * 1000 + ayah;

  /// Tafsir of a verse in [source], or null when it has none.
  static Future<String?> textOf(
    MushafTafsirSource source, {
    required int surah,
    required int ayah,
  }) async {
    if (!source.isDownloaded) return null;
    final book = await _book(source);
    return book[_key(surah, ayah)];
  }

  /// The verses [source] explains together with this one, in this surah.
  /// A book often writes one commentary for a passage, and the files repeat
  /// it under each verse of the passage (ar-Rum 2–3 in as-Sa'di).
  static Future<({int from, int to})> spanOf(
    MushafTafsirSource source, {
    required int surah,
    required int ayah,
  }) async {
    final one = (from: ayah, to: ayah);
    if (!source.isDownloaded) return one;
    final book = await _book(source);
    final text = book[_key(surah, ayah)];
    if (text == null) return one;
    var from = ayah, to = ayah;
    while (book[_key(surah, from - 1)] == text) {
      from--;
    }
    while (book[_key(surah, to + 1)] == text) {
      to++;
    }
    return (from: from, to: to);
  }

  static Future<Map<int, String>> _book(MushafTafsirSource source) {
    return _books.putIfAbsent(source.id, () async {
      try {
        final Uint8List bytes;
        if (source.isBundled) {
          final data = await rootBundle.load(
            source.asset ?? 'packages/quran_library/assets/$_bundledFile',
          );
          bytes = data.buffer.asUint8List();
        } else {
          final dir = await getApplicationDocumentsDirectory();
          File? file;
          for (final name in source.fileNames) {
            final f = File('${dir.path}/$name');
            if (await f.exists()) {
              file = f;
              break;
            }
          }
          if (file == null) {
            throw FileSystemException('not found', source.fileNames.join(', '));
          }
          bytes = await file.readAsBytes();
        }
        return await compute(_decodeBook, bytes);
      } catch (e) {
        debugPrint('MushafTafsirEngine: could not read ${source.id}: $e');
        // Forget the failure so the next attempt tries again.
        unawaited(Future(() => _books.remove(source.id)));
        return const <int, String>{};
      }
    });
  }

  /// Downloads a book through the library. [onProgress] gets 0..1.
  static Future<bool> download(
    MushafTafsirSource source, {
    void Function(double progress)? onProgress,
  }) async {
    StreamSubscription<double>? sub;
    try {
      sub = TafsirCtrl.instance.progress.stream.listen(
        (v) => onProgress?.call((v > 1 ? v / 100 : v).clamp(0.0, 1.0)),
      );
      await init();
      await QuranLibrary().tafsirDownload(source.libraryIndex);
      _books.remove(source.id);
      return QuranLibrary().getTafsirDownloaded(source.libraryIndex) ||
          _onDisk(source.fileNames);
    } catch (e) {
      debugPrint('MushafTafsirEngine.download(${source.id}) failed: $e');
      return false;
    } finally {
      await sub?.cancel();
    }
  }
}

/// Isolate entry: gzip/JSON bytes → verse table with plain text.
///
/// Books come in two layouts: a list of rows `{sura, aya, text}`, or a map
/// `"s:a" → {text}` (or `{t}`) where a verse explained together with others
/// points to the verse holding the text (`"1:6": "1:7"`).
Map<int, String> _decodeBook(Uint8List bytes) {
  final isGzip = bytes.length > 2 && bytes[0] == 0x1f && bytes[1] == 0x8b;
  final text = utf8.decode(
    isGzip ? gzip.decode(bytes) : bytes,
    allowMalformed: true,
  );
  final data = json.decode(text);
  final book = <int, String>{};

  String clean(String raw) => raw
      .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
      // Paragraph ends become blank lines, so paragraphs stay apart.
      .replaceAll(RegExp(r'</p>|</div>', caseSensitive: false), '\n\n')
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .replaceAll('&quot;', '"')
      .replaceAll('&nbsp;', ' ')
      .replaceAll(RegExp(r'\n{3,}'), '\n\n')
      .trim();

  void put(int surah, int ayah, String raw) {
    final value = clean(raw);
    if (value.isEmpty) return;
    final key = surah * 1000 + ayah;
    // Some books split a verse over several rows.
    book[key] = book.containsKey(key) ? '${book[key]}\n\n$value' : value;
  }

  (int, int)? parseKey(String k) {
    final parts = k.split(':');
    if (parts.length != 2) return null;
    final s = int.tryParse(parts[0]);
    final a = int.tryParse(parts[1]);
    return s == null || a == null ? null : (s, a);
  }

  String? textOf(Object? value) {
    if (value is Map) {
      final t = value['text'] ?? value['t'];
      return t?.toString();
    }
    return null;
  }

  if (data is List) {
    for (final row in data) {
      if (row is! Map) continue;
      final surah = (row['sura'] as num?)?.toInt();
      final ayah = (row['aya'] as num?)?.toInt();
      if (surah == null || ayah == null) continue;
      put(surah, ayah, row['text']?.toString() ?? '');
    }
  } else if (data is Map) {
    for (final entry in data.entries) {
      final key = parseKey(entry.key.toString());
      if (key == null) continue;
      var value = entry.value;
      // Follow a pointer to the verse that holds the shared text.
      if (value is String) value = data[value];
      final t = textOf(value);
      if (t != null) put(key.$1, key.$2, t);
    }
  }
  return book;
}
