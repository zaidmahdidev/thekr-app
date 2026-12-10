import 'package:flutter/foundation.dart';
import 'package:quran_library/quran_library.dart';
import 'package:thekr_app/features/sync/models/sync_snapshot.dart';

/// A verse drawn with the Mushaf page fonts: each part uses the font of the
/// page it sits on (a verse can continue onto the next page).
class QuranAyahGlyphs {
  final List<({String glyphs, String fontFamily})> parts;

  const QuranAyahGlyphs(this.parts);
}

/// What is left of the old reader: the library's own bookmarks (kept for
/// users coming from it, moved to collections by the migration, and still
/// carried in backups) and a verse in the page fonts for the home screen.
/// Every call is guarded, so a library change degrades, never crashes.
class MushafLegacyLibrary {
  MushafLegacyLibrary._();

  /// A verse in the Mushaf page fonts, or null when it cannot be drawn.
  static Future<QuranAyahGlyphs?> ayahGlyphs({
    required int surah,
    required int ayah,
    required int page,
    required bool isDark,
  }) async {
    try {
      final parts = <({String glyphs, String fontFamily})>[];
      // The verse may start on the previous page or continue onto the next.
      for (final p in [page - 1, page, page + 1]) {
        if (p < 1 || p > 604) continue;
        await QuranFontsService.ensurePagesLoaded(p, radius: 0);
        final buffer = StringBuffer();
        for (final block in QuranCtrl.instance.getQpcLayoutBlocksForPageSync(
          p,
        )) {
          if (block is! QpcV4AyahLineBlock) continue;
          for (final segment in block.segments) {
            if (segment.surahNumber == surah && segment.ayahNumber == ayah) {
              buffer.write(segment.glyphs);
            }
          }
        }
        if (buffer.isNotEmpty) {
          parts.add((
            glyphs: buffer.toString(),
            fontFamily: QuranCtrl.instance.getFontPath(p - 1, isDark: isDark),
          ));
        }
      }
      return parts.isEmpty ? null : QuranAyahGlyphs(parts);
    } catch (e) {
      debugPrint('MushafLegacyLibrary.ayahGlyphs($surah:$ayah) failed: $e');
      return null;
    }
  }

  /// The old reader's bookmarks in the form the account stores.
  static List<SyncBookmark> bookmarksForSync() {
    try {
      return BookmarksCtrl.instance.bookmarks.values
          .expand((list) => list)
          .where((b) => b.page != -1)
          .map(
            (b) => SyncBookmark(
              id: b.id,
              colorCode: b.colorCode,
              name: b.name,
              ayahId: b.ayahId,
              ayahNumber: b.ayahNumber,
              page: b.page,
            ),
          )
          .toList();
    } catch (_) {
      return const [];
    }
  }

  /// Replaces the old reader's bookmarks with [bookmarks] (from a backup).
  static void loadSyncedBookmarks(Iterable<SyncBookmark> bookmarks) {
    try {
      // The three default colours stay present even when empty, as the
      // library creates them on its own first run.
      final byColor = <int, List<BookmarkModel>>{
        0xAAFFD354: [],
        0xAAF36077: [],
        0xAA00CD00: [],
      };
      for (final b in bookmarks) {
        byColor
            .putIfAbsent(b.colorCode, () => [])
            .add(
              BookmarkModel(
                id: b.id,
                colorCode: b.colorCode,
                name: b.name,
                ayahId: b.ayahId,
                ayahNumber: b.ayahNumber,
                page: b.page,
              ),
            );
      }
      BookmarksCtrl.instance.initBookmarks(
        userBookmarks: byColor,
        overwrite: true,
      );
    } catch (_) {}
  }
}
