import 'dart:async';
import 'dart:ui';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:thekr_app/features/mushaf/models/mushaf_models.dart';

/// What is highlighted on the pages, in separate layers so the verse being
/// recited, the user's selection and a "you are here" pulse never overwrite
/// each other.
@immutable
class MushafHighlights {
  /// Verses the user selected (long-press, or long-press and drag), in order.
  final List<int> selected;

  /// Verse being recited.
  final int? playing;

  /// Verse to pulse once (after a jump from the index, search, a bookmark).
  final int? pulse;

  /// Category colour of each marked verse (bookmarks / collections).
  final Map<int, Color> marks;

  const MushafHighlights({
    this.selected = const [],
    this.playing,
    this.pulse,
    this.marks = const {},
  });

  MushafHighlights copyWith({
    List<int>? selected,
    int? Function()? playing,
    int? Function()? pulse,
    Map<int, Color>? marks,
  }) => MushafHighlights(
    selected: selected ?? this.selected,
    playing: playing == null ? this.playing : playing(),
    pulse: pulse == null ? this.pulse : pulse(),
    marks: marks ?? this.marks,
  );

  /// The layers that touch the given verses, for one line of a page.
  MushafLineLayers layersFor(Set<int> ayahs) {
    final marked = <int, Color>{};
    for (final uq in ayahs) {
      final c = marks[uq];
      if (c != null) marked[uq] = c;
    }
    return MushafLineLayers(
      selected: {
        for (final uq in selected)
          if (ayahs.contains(uq)) uq,
      },
      playing: playing != null && ayahs.contains(playing) ? playing : null,
      pulse: pulse != null && ayahs.contains(pulse) ? pulse : null,
      marks: marked,
    );
  }
}

/// The highlight layers of one line. Value-equal, so a line rebuilds only when
/// its own highlights change.
@immutable
class MushafLineLayers {
  final Set<int> selected;
  final int? playing;
  final int? pulse;
  final Map<int, Color> marks;

  const MushafLineLayers({
    required this.selected,
    required this.playing,
    required this.pulse,
    required this.marks,
  });

  bool get isEmpty =>
      selected.isEmpty && playing == null && pulse == null && marks.isEmpty;

  @override
  bool operator ==(Object other) =>
      other is MushafLineLayers &&
      setEquals(other.selected, selected) &&
      other.playing == playing &&
      other.pulse == pulse &&
      mapEquals(other.marks, marks);

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(selected),
    playing,
    pulse,
    Object.hashAllUnordered(
      marks.entries.map((e) => Object.hash(e.key, e.value)),
    ),
  );
}

class MushafHighlightNotifier extends StateNotifier<MushafHighlights> {
  MushafHighlightNotifier() : super(const MushafHighlights());

  Timer? _pulseTimer;

  /// Selects one verse (replacing any selection).
  void select(int uq) => state = state.copyWith(selected: [uq]);

  /// Selects every verse from [from] to [to] inclusive, in Mushaf order.
  void selectRange(int from, int to) {
    final a = from < to ? from : to;
    final b = from < to ? to : from;
    state = state.copyWith(selected: [for (var uq = a; uq <= b; uq++) uq]);
  }

  void clearSelection() {
    if (state.selected.isNotEmpty) state = state.copyWith(selected: const []);
  }

  void setPlaying(int? uq) => state = state.copyWith(playing: () => uq);

  /// Pulses [uq] for a moment.
  void pulse(int uq) {
    _pulseTimer?.cancel();
    state = state.copyWith(pulse: () => uq);
    _pulseTimer = Timer(const Duration(milliseconds: 1600), () {
      if (mounted) state = state.copyWith(pulse: () => null);
    });
  }

  void setMarks(Map<int, Color> marks) => state = state.copyWith(marks: marks);

  @override
  void dispose() {
    _pulseTimer?.cancel();
    super.dispose();
  }
}

final mushafHighlightProvider =
    StateNotifierProvider<MushafHighlightNotifier, MushafHighlights>(
      (ref) => MushafHighlightNotifier(),
    );

/// The word under the finger when a verse was long-pressed: the verse
/// sheet opens on it rather than on the verse's first word. Read once by
/// the sheet, which clears it.
final mushafPressedWordProvider = StateProvider<MushafWord?>((ref) => null);
