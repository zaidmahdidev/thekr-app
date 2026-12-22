import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/features/mushaf/engine/mushaf_surah_details_engine.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_surah_details.dart';

/// What is known about a surah, section by section, or null when the
/// information could not be read.
final mushafSurahDetailsProvider =
    FutureProvider.family<MushafSurahDetails?, int>(
      (ref, surah) async => (await MushafSurahDetailsEngine.all())[surah],
    );
