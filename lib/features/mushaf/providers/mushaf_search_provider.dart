import 'dart:async';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/core/services/cache_helper.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';

// ------------------------------------------------------------------ text

/// Text helpers shared by the index and the search, so both understand a
/// query the same way.
class MushafSearchText {
  MushafSearchText._();

  static final RegExp _marks = RegExp('[ؐ-ًؚ-ٰٟۖ-ۭـ]');
  static final RegExp _spaces = RegExp(r'\s+');
  static final RegExp _digitsOnly = RegExp(r'^\d+$');

  /// Verses never need fewer letters than this to be searched; a single
  /// letter matches nearly every verse and tells the reader nothing.
  static const int minQueryLength = 2;

  /// The surah name as a reader expects to read it: no diacritics and no
  /// "سورة" ("البقرة"). The engine's `plainName` unifies ة/ه for search, so
  /// it is not meant for display.
  static String surahTitle(MushafSurah surah) {
    final t = surah.name.replaceAll(_marks, '').replaceAll('ٱ', 'ا').trim();
    return t.startsWith('سورة ') ? t.substring(5).trim() : t;
  }

  /// Arabic-Indic and Persian digits as ASCII digits.
  static String asciiDigits(String text) {
    final out = StringBuffer();
    for (final c in text.runes) {
      if (c >= 0x0660 && c <= 0x0669) {
        out.writeCharCode(0x30 + c - 0x0660);
      } else if (c >= 0x06F0 && c <= 0x06F9) {
        out.writeCharCode(0x30 + c - 0x06F0);
      } else {
        out.writeCharCode(c);
      }
    }
    return out.toString();
  }

  /// A query as it is compared: ASCII digits, no diacritics, unified letter
  /// forms and single spaces.
  static String normalize(String text) =>
      MushafEngine.plain(asciiDigits(text)).replaceAll(_spaces, ' ').trim();

  /// [normalized] without a leading "سورة" (already normalized to "سوره").
  static String stripSurahWord(String normalized) {
    var t = normalized;
    for (final p in const ['سوره ', 'سوره']) {
      if (t.startsWith(p)) {
        t = t.substring(p.length).trim();
        break;
      }
    }
    return t;
  }

  static List<String>? _surahKeys;

  /// Normalized names of all surahs, without "سورة", index = number - 1.
  static List<String> get _keys => _surahKeys ??= [
    for (final s in MushafEngine.surahs()) stripSurahWord(normalize(s.name)),
  ];

  /// Surahs whose name or number fits [raw], in Mushaf order (the index's
  /// filter). Numbers match by prefix so "1" keeps 1, 10..19 and 100..114.
  static List<MushafSurah> filterSurahs(String raw) {
    final all = MushafEngine.surahs();
    final q = stripSurahWord(normalize(raw));
    if (q.isEmpty) return all;
    final keys = _keys;
    if (_digitsOnly.hasMatch(q)) {
      return [
        for (final s in all)
          if ('${s.number}'.startsWith(q)) s,
      ];
    }
    return [
      for (var i = 0; i < all.length && i < keys.length; i++)
        if (keys[i].contains(q)) all[i],
    ];
  }

  /// Surahs that best fit [raw], best first (the search's quick chips).
  static List<MushafSurah> rankSurahs(String raw, {int limit = 6}) {
    final all = MushafEngine.surahs();
    final q = stripSurahWord(normalize(raw));
    if (q.isEmpty) return const [];
    if (_digitsOnly.hasMatch(q)) {
      final s = MushafEngine.surah(int.parse(q));
      return s == null ? const [] : [s];
    }
    final keys = _keys;
    // One letter only names a surah exactly («ق», «ص»).
    if (q.length < minQueryLength) {
      return [
        for (var i = 0; i < all.length && i < keys.length; i++)
          if (keys[i] == q) all[i],
      ];
    }
    final exact = <MushafSurah>[];
    final prefix = <MushafSurah>[];
    final inside = <MushafSurah>[];
    for (var i = 0; i < all.length && i < keys.length; i++) {
      final k = keys[i];
      final bare = k.startsWith('ال') ? k.substring(2) : k;
      if (k == q || bare == q) {
        exact.add(all[i]);
      } else if (k.startsWith(q) || bare.startsWith(q)) {
        prefix.add(all[i]);
      } else if (k.contains(q)) {
        inside.add(all[i]);
      }
    }
    return [...exact, ...prefix, ...inside].take(limit).toList();
  }

  static final RegExp _numericRef = RegExp(
    r'^(\d{1,3})\s*[:/\-.,،\s]\s*(\d{1,3})$',
  );
  static final RegExp _namedRef = RegExp(r'^(.*?)\s*[:/\-.,،\s]\s*(\d{1,3})$');

  /// The verse a query points at directly: "2:255", "٢ ٢٥٥", "البقرة 255",
  /// "سورة البقرة آية ٢٥٥". Null when the query is not such a reference.
  static MushafAyah? parseAyahRef(String raw) {
    final t = normalize(raw);
    int? surah;
    int? number;
    final numeric = _numericRef.firstMatch(t);
    if (numeric != null) {
      surah = int.parse(numeric.group(1)!);
      number = int.parse(numeric.group(2)!);
    } else {
      final named = _namedRef.firstMatch(t);
      if (named == null) return null;
      var name = stripSurahWord(named.group(1)!.trim());
      for (final suffix in const [' الايه', ' ايه']) {
        if (name.endsWith(suffix)) {
          name = name.substring(0, name.length - suffix.length).trim();
        }
      }
      if (name.isEmpty) return null;
      final best = rankSurahs(name, limit: 1);
      if (best.isEmpty) return null;
      surah = best.first.number;
      number = int.parse(named.group(2)!);
    }
    final s = MushafEngine.surah(surah);
    if (s == null || number < 1 || number > s.ayahCount) return null;
    return MushafEngine.ayahOf(surah, number);
  }

  /// The first [count] words of [text], for one-line previews.
  static String firstWords(String text, int count) {
    final words = text.trim().split(_spaces);
    if (words.length <= count) return text.trim();
    return words.take(count).join(' ');
  }
}

// ---------------------------------------------------------------- results

/// One verse a query matched.
class MushafSearchHit {
  final int uq;
  final int surah;
  final int number;
  final int page;

  /// Plain (imla'i) text of the verse, as shown in the result card.
  final String text;

  /// Start and end offsets of each match in [text], flattened
  /// (`[s0, e0, s1, e1, ...]`).
  final List<int> ranges;

  const MushafSearchHit({
    required this.uq,
    required this.surah,
    required this.number,
    required this.page,
    required this.text,
    required this.ranges,
  });
}

/// Everything one query found.
class MushafSearchOutcome {
  /// The normalized query these results belong to.
  final String query;
  final bool wholeWord;
  final List<MushafSearchHit> hits;
  final int surahCount;

  /// Number of matches across all verses (a word can repeat in a verse).
  final int occurrences;

  const MushafSearchOutcome({
    required this.query,
    required this.wholeWord,
    required this.hits,
    required this.surahCount,
    required this.occurrences,
  });
}

// ----------------------------------------------------------------- worker

/// One verse prepared for search: the text shown and its normalized form.
class _SearchEntry {
  final int uq;
  final int surah;
  final int number;
  final int page;
  final String text;
  final String norm;

  _SearchEntry(this.uq, this.surah, this.number, this.page, this.text)
    : norm = MushafEngine.plain(text);
}

typedef _RawEntry = (int uq, int surah, int number, int page, String text);

bool _isBoundary(String s, int i) => i < 0 || i >= s.length || s[i] == ' ';

/// Offset in [orig] of each character of `MushafEngine.plain(orig)`, plus the
/// end. `plain` only drops characters or swaps one for one, so walking both
/// strings together is exact and cheap.
List<int> _offsetMap(String orig, String norm) {
  final map = List<int>.filled(norm.length + 1, orig.length);
  var j = 0;
  for (var i = 0; i < orig.length && j < norm.length; i++) {
    final c = orig[i];
    if (c == norm[j] || MushafEngine.plain(c).isNotEmpty) {
      map[j++] = i;
    }
  }
  return map;
}

MushafSearchOutcome _search(
  List<_SearchEntry> entries,
  String query,
  bool wholeWord,
) {
  final hits = <MushafSearchHit>[];
  final surahs = <int>{};
  var occurrences = 0;
  if (query.isEmpty) {
    return MushafSearchOutcome(
      query: query,
      wholeWord: wholeWord,
      hits: hits,
      surahCount: 0,
      occurrences: 0,
    );
  }
  for (final e in entries) {
    List<int>? found;
    var from = 0;
    while (true) {
      final i = e.norm.indexOf(query, from);
      if (i < 0) break;
      final end = i + query.length;
      if (!wholeWord ||
          (_isBoundary(e.norm, i - 1) && _isBoundary(e.norm, end))) {
        (found ??= []).addAll([i, end]);
        from = end;
      } else {
        from = i + 1;
      }
    }
    if (found == null) continue;
    occurrences += found.length ~/ 2;
    surahs.add(e.surah);
    final map = _offsetMap(e.text, e.norm);
    hits.add(
      MushafSearchHit(
        uq: e.uq,
        surah: e.surah,
        number: e.number,
        page: e.page,
        text: e.text,
        ranges: [for (final o in found) map[o]],
      ),
    );
  }
  return MushafSearchOutcome(
    query: query,
    wholeWord: wholeWord,
    hits: hits,
    surahCount: surahs.length,
    occurrences: occurrences,
  );
}

/// Entry of the search isolate: normalizes the Quran once, then answers
/// `(id, query, wholeWord)` messages with `(id, outcome)`.
void _workerMain((SendPort, List<_RawEntry>) args) {
  final (reply, raw) = args;
  final entries = [
    for (final (uq, surah, number, page, text) in raw)
      _SearchEntry(uq, surah, number, page, text),
  ];
  final port = ReceivePort();
  reply.send(port.sendPort);
  port.listen((message) {
    if (message is (int, String, bool)) {
      final (id, query, wholeWord) = message;
      reply.send((id, _search(entries, query, wholeWord)));
    }
  });
}

/// A long-lived isolate holding the normalized Quran, so each query only
/// costs a scan, never a copy of the text or work on the UI thread.
class _SearchWorker {
  _SearchWorker._();

  static Future<_SearchWorker>? _instance;

  /// The shared worker, started on first use and kept for the app's life.
  static Future<_SearchWorker> instance() {
    final existing = _instance;
    if (existing != null) return existing;
    final started = _instance = _start();
    // A failed start (data not loaded yet) must not stick.
    started.then<void>(
      (_) {},
      onError: (Object _) {
        _instance = null;
      },
    );
    return started;
  }

  SendPort? _send;
  List<_SearchEntry>? _local;
  final Map<int, Completer<MushafSearchOutcome>> _pending = {};
  int _nextId = 0;

  static Future<_SearchWorker> _start() async {
    await MushafEngine.ready();
    final raw = <_RawEntry>[
      for (final a in MushafEngine.allAyahs())
        (a.uq, a.surah, a.number, a.page, a.plain),
    ];
    if (raw.isEmpty) throw StateError('Quran text is not loaded');

    final worker = _SearchWorker._();
    if (kIsWeb) {
      worker._local = _localEntries(raw);
      return worker;
    }
    final port = ReceivePort();
    final ready = Completer<SendPort>();
    port.listen((message) {
      if (message is SendPort) {
        ready.complete(message);
      } else if (message is (int, MushafSearchOutcome)) {
        worker._pending.remove(message.$1)?.complete(message.$2);
      }
    });
    try {
      await Isolate.spawn(_workerMain, (
        port.sendPort,
        raw,
      ), debugName: 'mushaf-search');
      worker._send = await ready.future;
    } catch (e) {
      debugPrint('Mushaf search isolate failed, searching inline: $e');
      port.close();
      worker._local = _localEntries(raw);
    }
    return worker;
  }

  static List<_SearchEntry> _localEntries(List<_RawEntry> raw) => [
    for (final (uq, surah, number, page, text) in raw)
      _SearchEntry(uq, surah, number, page, text),
  ];

  Future<MushafSearchOutcome> search(String query, bool wholeWord) {
    final local = _local;
    final send = _send;
    if (local != null || send == null) {
      return Future.value(_search(local ?? const [], query, wholeWord));
    }
    final id = _nextId++;
    final completer = Completer<MushafSearchOutcome>();
    _pending[id] = completer;
    send.send((id, query, wholeWord));
    return completer.future;
  }
}

// ------------------------------------------------------------------ state

/// What the search sheet shows.
@immutable
class MushafSearchState {
  /// The text in the field, as typed.
  final String query;

  /// [query] normalized, as compared with the verses.
  final String normalized;

  /// Match whole words only («بحث مطابق»).
  final bool wholeWord;

  /// A verse search is pending for the current query.
  final bool searching;

  /// Results of the last finished search; may lag [query] while typing so
  /// the list does not flash empty between keystrokes.
  final MushafSearchOutcome? outcome;

  /// Surahs whose name fits the query, shown as quick chips.
  final List<MushafSurah> surahs;

  /// The verse the query points at directly ("2:255", "البقرة 255").
  final MushafAyah? jump;

  const MushafSearchState({
    this.query = '',
    this.normalized = '',
    this.wholeWord = false,
    this.searching = false,
    this.outcome,
    this.surahs = const [],
    this.jump,
  });

  bool get isEmpty => normalized.isEmpty;

  bool get tooShort =>
      normalized.isNotEmpty &&
      normalized.length < MushafSearchText.minQueryLength;
}

class MushafSearchNotifier extends StateNotifier<MushafSearchState> {
  MushafSearchNotifier()
    : super(MushafSearchState(wholeWord: _readWholeWord())) {
    // Build the index while the sheet opens, so the first query is instant.
    unawaited(_SearchWorker.instance().then((_) {}, onError: (_) {}));
  }

  static const _wholeWordKey = 'mushaf.search.wholeWord';
  static const _debounce = Duration(milliseconds: 200);

  Timer? _timer;
  int _ticket = 0;

  static bool _readWholeWord() =>
      CacheHelper.getData(key: _wholeWordKey) == true;

  void setQuery(String raw) {
    if (raw == state.query) return;
    final normalized = MushafSearchText.normalize(raw);
    final searchable = normalized.length >= MushafSearchText.minQueryLength;
    _timer?.cancel();
    final ticket = ++_ticket;
    state = MushafSearchState(
      query: raw,
      normalized: normalized,
      wholeWord: state.wholeWord,
      searching: searchable,
      outcome: searchable ? state.outcome : null,
      surahs: MushafSearchText.rankSurahs(raw),
      jump: MushafSearchText.parseAyahRef(raw),
    );
    if (!searchable) return;
    _timer = Timer(_debounce, () => _run(ticket));
  }

  void setWholeWord(bool value) {
    if (value == state.wholeWord) return;
    CacheHelper.saveData(key: _wholeWordKey, value: value);
    final searchable =
        state.normalized.length >= MushafSearchText.minQueryLength;
    _timer?.cancel();
    final ticket = ++_ticket;
    state = MushafSearchState(
      query: state.query,
      normalized: state.normalized,
      wholeWord: value,
      searching: searchable,
      outcome: state.outcome,
      surahs: state.surahs,
      jump: state.jump,
    );
    if (searchable) _run(ticket);
  }

  Future<void> _run(int ticket) async {
    final query = state.normalized;
    final wholeWord = state.wholeWord;
    MushafSearchOutcome outcome;
    try {
      final worker = await _SearchWorker.instance();
      outcome = await worker.search(query, wholeWord);
    } catch (e) {
      debugPrint('Mushaf search failed: $e');
      outcome = MushafSearchOutcome(
        query: query,
        wholeWord: wholeWord,
        hits: const [],
        surahCount: 0,
        occurrences: 0,
      );
    }
    if (!mounted || ticket != _ticket) return;
    state = MushafSearchState(
      query: state.query,
      normalized: state.normalized,
      wholeWord: state.wholeWord,
      searching: false,
      outcome: outcome,
      surahs: state.surahs,
      jump: state.jump,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}

/// Search state of the open search sheet; it starts fresh on every opening.
final mushafSearchProvider =
    StateNotifierProvider.autoDispose<MushafSearchNotifier, MushafSearchState>(
      (ref) => MushafSearchNotifier(),
    );

// ----------------------------------------------------------------- recent

/// The last searches, newest first, kept on the device.
class MushafRecentSearchesNotifier extends StateNotifier<List<String>> {
  MushafRecentSearchesNotifier() : super(_read());

  static const _key = 'mushaf.recentSearches';
  static const int max = 10;

  static List<String> _read() {
    final value = CacheHelper.getData(key: _key);
    return value is List ? value.whereType<String>().take(max).toList() : [];
  }

  void add(String query) {
    final q = query.trim();
    if (MushafSearchText.normalize(q).isEmpty) return;
    final key = MushafSearchText.normalize(q);
    state = [
      q,
      ...state.where((e) => MushafSearchText.normalize(e) != key),
    ].take(max).toList();
    CacheHelper.saveData(key: _key, value: state);
  }

  void remove(String query) {
    state = [...state.where((e) => e != query)];
    CacheHelper.saveData(key: _key, value: state);
  }

  void clear() {
    state = const [];
    CacheHelper.removeData(key: _key);
  }
}

final mushafRecentSearchesProvider =
    StateNotifierProvider<MushafRecentSearchesNotifier, List<String>>(
      (ref) => MushafRecentSearchesNotifier(),
    );
