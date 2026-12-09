import 'package:flutter/material.dart';
import 'package:thekr_app/features/mushaf/widgets/chrome/mushaf_sheet.dart';

/// Opens a tall reader sheet (index, search) over the dimmed page.
Future<T?> showMushafSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) {
  return showMushafModal<T>(
    context,
    builder: (context) => MushafSheetShell(child: builder(context)),
  );
}

/// Frame of the index and search sheets: the shared reader sheet, full
/// height, edge to edge (their lists bring their own margins).
class MushafSheetShell extends StatelessWidget {
  const MushafSheetShell({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return MushafSheet(fill: true, padded: false, child: child);
  }
}
