import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_surah_details.dart';

/// The surahs' information, shipped with the app (from Quranpedia, the
/// encyclopedia of Osoul Center): read once, in the background, and kept.
class MushafSurahDetailsEngine {
  MushafSurahDetailsEngine._();

  static const _asset = 'packages/quran_library/assets/data/surah_info.json.gz';

  /// Where the information comes from, as shown under it.
  static const source = 'الموسوعة القرآنية (quranpedia.net)';

  static Future<Map<int, MushafSurahDetails>>? _all;

  static Future<Map<int, MushafSurahDetails>> all() => _all ??= () async {
    try {
      final data = await rootBundle.load(_asset);
      return await compute(_decode, data.buffer.asUint8List());
    } catch (e) {
      debugPrint('MushafSurahDetails: could not read: $e');
      // Forget the failure so the next attempt tries again.
      _all = null;
      return const <int, MushafSurahDetails>{};
    }
  }();
}

Map<int, MushafSurahDetails> _decode(Uint8List bytes) {
  final json = jsonDecode(utf8.decode(gzip.decode(bytes))) as Map;
  final surahs = (json['surahs'] as Map).cast<String, dynamic>();
  return {
    for (final e in surahs.entries)
      int.parse(e.key): MushafSurahDetails.fromJson(
        Map<String, dynamic>.from(e.value as Map),
      ),
  };
}
