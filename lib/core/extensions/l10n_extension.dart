import 'package:flutter/widgets.dart';
import 'package:thekr_app/l10n/gen/l10n.dart';

export 'package:thekr_app/l10n/gen/l10n.dart';

extension L10nContextExtension on BuildContext {
  /// The app's texts in the current language.
  L10n get l10n => L10n.of(this);
}
