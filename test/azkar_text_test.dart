import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:thekr_app/features/azkar/data/azkar_model.dart';

/// The text without vowels, hamza and letter-shape differences, so the
/// Uthmani script of the Quran data and the adhkar's own spelling can be compared.
String _plain(String text) {
  var t = text
      .replaceAll(RegExp('[ؐ-ًؚ-ٰٟۖ-ۭـ]'), '')
      .replaceAll('ٱ', 'ا')
      .replaceAll(RegExp('[أإآ]'), 'ا')
      .replaceAll('ى', 'ي')
      .replaceAll('ة', 'ه')
      .replaceAll('ؤ', 'و')
      .replaceAll('ئ', 'ي');
  t = t.replaceAll(RegExp('[^ء-ي ]'), ' ');
  return t.replaceAll(RegExp(r'\s+'), ' ').trim();
}

/// The adhkar of every list: (list name, zekr, repeat, bless).
List<({String list, String zekr, String repeat, String bless})> _all() => [
  for (final entry in azkarList.entries)
    for (final item in entry.value as List)
      (
        list: entry.key as String,
        zekr: (item as Map)['zekr'] as String,
        repeat: item['repeat'] as String,
        bless: (item['bless'] ?? '') as String,
      ),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final all = _all();
  final evening = all.where((e) => e.list == 'أذكار المساء').toList();

  test('every dhikr has a count and a text', () {
    for (final item in all) {
      expect(int.tryParse(item.repeat), isNotNull, reason: item.zekr);
      expect(item.zekr.trim(), isNotEmpty, reason: item.list);
    }
    expect(evening.length, 29);
  });

  group('the verses are the Quran', () {
    late String emlaei; // the Quran data, in plain spelling
    late String uthmani; // and in the Uthmani script
    late List<dynamic> surahs;

    setUpAll(() async {
      final data = await rootBundle.load(
        'packages/quran_library/assets/jsons/quranV4.json.gz',
      );
      final json = jsonDecode(
        utf8.decode(gzip.decode(data.buffer.asUint8List())),
      );
      surahs = json['data']['surahs'] as List;
      final ayahs = [
        for (final s in surahs) ...(s['ayahs'] as List),
      ];
      emlaei = ayahs
          .map((a) => _plain(a['aya_text_emlaey'] as String))
          .join(' ')
          .replaceAll('ييوده', 'يووده');
      uthmani = ayahs.map((a) => _plain(a['text'] as String)).join(' ');
    });

    String quran(int surah, int from, int to) => (surahs[surah - 1]['ayahs']
            as List)
        .where((a) => a['numberInSurah'] >= from && a['numberInSurah'] <= to)
        .map((a) => _plain(a['aya_text_emlaey'] as String))
        .join(' ');

    String evening0(int index) {
      var t = _plain(evening[index].zekr.replaceAll(r'\n', ' '));
      t = t.replaceFirst(RegExp(r'^(اعوذ بالله من الشيطان الرجيم )?'), '');
      t = t.replaceFirst(RegExp(r'^(بسم الله الرحمن الرحيم )?'), '');
      return t.replaceFirst(RegExp(r'\s*البقره\s*$'), '');
    }

    test('the evening verses, word for word', () {
      expect(evening0(0).replaceAll('يووده', 'ييوده'), quran(2, 255, 255));
      expect(evening0(1), quran(2, 285, 286));
      expect(evening0(2), quran(112, 1, 4));
      expect(evening0(3), quran(113, 1, 5));
      expect(evening0(4), quran(114, 1, 6));
    });

    test('every verse in every list is in the Quran', () {
      for (final item in all) {
        var spans = RegExp('﴿(.*?)﴾', dotAll: true)
            .allMatches(item.zekr)
            .map((m) => m.group(1)!)
            .toList();
        if (spans.isEmpty &&
            RegExp('آمَنَ الرَّسُولُ|تَبَٰرَكَ').hasMatch(item.zekr)) {
          spans = [item.zekr.replaceFirst(RegExp(r'^.*?\n', dotAll: true), '')];
        }
        for (final span in spans) {
          for (final part in span.split('*')) {
            var p = _plain(part).replaceAll(RegExp(r'\d+'), '').trim();
            p = p.replaceFirst(RegExp(r'^بسم الله الرحمن الرحيم\s*'), '');
            p = p.replaceFirst(RegExp(r'\s*البقره\s*$'), '');
            if (p.split(' ').length < 2) continue;
            expect(
              emlaei.contains(p) || uthmani.contains(p),
              true,
              reason: '${item.list}: $p',
            );
          }
        }
      }
    });
  });

  group('mistakes that were found are not back (any list)', () {
    final text = all.map((e) => '${e.zekr}\n${e.bless}').join('\n');
    const d = '[ً-ٰٟ]*'; // vowels between letters

    test('no stray apostrophe before a verse', () {
      expect(RegExp("'(?=﴿|آ)").hasMatch(text), false);
    });

    test('"this night" is "hadhihi", and the pronoun vowels are right', () {
      expect(RegExp('هـذا الليلة').hasMatch(text), false);
      expect(RegExp('ه[ُِ]ا').hasMatch(text), false);
    });

    test('"a\'udhu bika" and "wa-n-nas" have no wrong space or joint', () {
      expect(RegExp('أ${d}ع${d}ـ?و${d}ذ${d}ب${d}ك').hasMatch(text), false);
      expect(
        RegExp('الْجِنَّةِ و$d\s+الن').hasMatch(text.replaceAll(RegExp(d), '')),
        false,
      );
      expect(
        RegExp('الجنه و\s+الناس').hasMatch(_plain(text)),
        false,
      );
    });

    test('"qadir" is nominative', () {
      expect(RegExp('ش${d}ي${d}ء${d}ِ ق${d}د${d}ي${d}ر${d}ِ').hasMatch(text), false);
    });

    test('the tahlil said ten times has the reward of ten', () {
      for (final item in all.where((e) => e.repeat == '10')) {
        expect(
          item.bless.contains('عدل عشر رقاب'),
          false,
          reason: '${item.list}: a hundred-times reward on ten times',
        );
      }
      for (final list in ['أذكار الصباح', 'أذكار المساء']) {
        final tahlil = all.firstWhere(
          (e) =>
              e.list == list &&
              e.repeat == '10' &&
              e.zekr.contains('لَا شَرِيكَ لَهُ'),
        );
        expect(tahlil.bless, contains('أربعة أنفس من ولد إسماعيل'));
      }
    });

    test('the evening list does not speak of the morning', () {
      final gratitude = evening.firstWhere(
        (e) => e.zekr.contains('أَمسى بي') || e.zekr.contains('أَمْسَى بِي') ||
            e.zekr.contains('ما أَمسى'),
      );
      expect(gratitude.bless, contains('ليلته'));
    });
  });
}
