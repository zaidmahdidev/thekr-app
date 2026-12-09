import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_reciter.dart';

/// Recitations saved on the device, verse by verse, one folder per reciter
/// (`mushaf_audio/<reciter folder>/SSSAAA.mp3`). The player uses a saved
/// verse instead of streaming it, so downloaded surahs play offline.
class MushafAudioDownloads {
  MushafAudioDownloads._();

  static String? _root;

  /// Resolves the folder; call once before [fileOf] (the reader does).
  static Future<void> init() async {
    if (_root != null) return;
    final docs = await getApplicationDocumentsDirectory();
    _root = '${docs.path}/mushaf_audio';
  }

  static String _name(int surah, int ayah) =>
      '${surah.toString().padLeft(3, '0')}${ayah.toString().padLeft(3, '0')}.mp3';

  static String? _folder(MushafReciter r) =>
      _root == null ? null : '$_root/${r.folder}';

  /// Path of a saved verse, or null when it is not on the device.
  static String? fileOf(MushafReciter r, int surah, int ayah) {
    final folder = _folder(r);
    if (folder == null) return null;
    final f = File('$folder/${_name(surah, ayah)}');
    return f.existsSync() ? f.path : null;
  }

  /// Surahs fully saved for [r].
  static Set<int> savedSurahs(MushafReciter r) {
    final folder = _folder(r);
    if (folder == null || !Directory(folder).existsSync()) return const {};
    final names = Directory(folder)
        .listSync()
        .map((e) => e.path.split(Platform.pathSeparator).last.split('/').last)
        .toSet();
    final saved = <int>{};
    for (final s in MushafEngine.surahs()) {
      var all = true;
      for (var a = 1; a <= s.ayahCount; a++) {
        if (!names.contains(_name(s.number, a))) {
          all = false;
          break;
        }
      }
      if (all) saved.add(s.number);
    }
    return saved;
  }

  /// Saves surahs [fromSurah]..[toSurah] for [r], skipping verses already
  /// saved. [onProgress] gets 0..1; [isCancelled] is checked between verses.
  /// Returns false when a verse could not be fetched.
  static Future<bool> download(
    MushafReciter r, {
    required int fromSurah,
    required int toSurah,
    required void Function(double progress, int surah) onProgress,
    required bool Function() isCancelled,
  }) async {
    await init();
    final folder = Directory(_folder(r)!);
    if (!folder.existsSync()) folder.createSync(recursive: true);

    final verses = <(int, int)>[
      for (var s = fromSurah; s <= toSurah; s++)
        for (var a = 1; a <= (MushafEngine.surah(s)?.ayahCount ?? 0); a++)
          (s, a),
    ];
    final client = HttpClient()
      ..connectionTimeout = const Duration(seconds: 15);
    try {
      for (var i = 0; i < verses.length; i++) {
        if (isCancelled()) return true;
        final (s, a) = verses[i];
        final target = File('${folder.path}/${_name(s, a)}');
        if (!target.existsSync()) {
          final request = await client.getUrl(Uri.parse(r.urlOf(s, a)));
          final response = await request.close();
          if (response.statusCode != 200) return false;
          // Written to a temporary name first, so a cut download never
          // leaves a broken verse that would be taken as saved.
          final part = File('${target.path}.part');
          await response.pipe(part.openWrite());
          await part.rename(target.path);
        }
        onProgress((i + 1) / verses.length, s);
      }
      return true;
    } catch (e) {
      debugPrint('MushafAudioDownloads.download failed: $e');
      return false;
    } finally {
      client.close(force: true);
    }
  }

  static void deleteSurah(MushafReciter r, int surah) {
    final folder = _folder(r);
    if (folder == null) return;
    final count = MushafEngine.surah(surah)?.ayahCount ?? 0;
    for (var a = 1; a <= count; a++) {
      final f = File('$folder/${_name(surah, a)}');
      if (f.existsSync()) f.deleteSync();
    }
  }

  /// Deletes every saved verse of [r], or of every reciter.
  static void deleteAll([MushafReciter? r]) {
    final root = _root;
    if (root == null) return;
    final dir = Directory(r == null ? root : '$root/${r.folder}');
    if (dir.existsSync()) dir.deleteSync(recursive: true);
  }
}
