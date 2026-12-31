import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/core/widgets/widgets.dart';
import '../models/umrah_models.dart';
import '../providers/umrah_text.dart';
import 'umrah_disclaimer.dart';
import 'umrah_font_actions.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';
import 'package:thekr_app/core/localization/app_language.dart';

/// Mistakes many pilgrims make, each with the correct way next to it. Shared by
/// the Umrah and the Hajj guides.
class UmrahMistakesPage extends ConsumerWidget {
  const UmrahMistakesPage({
    super.key,
    required this.mistakes,
    String? title,
    String? intro,
  }) : _title = title, _intro = intro;

  final List<UmrahMistake> mistakes;
  final String? _title;
  String get title => _title ?? AppLanguage.l10n.qCommonMistakes;
  final String? _intro;
  String get intro => _intro ?? AppLanguage.l10n.qKnowingTheseMistakesBeforeYou;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = ref.watch(umrahTextProvider);

    return AppScaffold(
      appBar: BaseAppBar(title: title, actions: umrahFontActions(ref)),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          context.insets.md,
          context.insets.sm,
          context.insets.md,
          context.insets.lg + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          Text(
            intro,
            style: text.body(context, color: context.colors.textSecondary),
          ),
          SizedBox(height: context.insets.md),
          for (final mistake in mistakes) _MistakeCard(mistake: mistake),
          SizedBox(height: context.insets.sm),
          const UmrahDisclaimer(),
        ],
      ),
    );
  }
}

class _MistakeCard extends ConsumerWidget {
  const _MistakeCard({required this.mistake});

  final UmrahMistake mistake;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final text = ref.watch(umrahTextProvider);
    final colors = context.colors;

    return Container(
      margin: EdgeInsets.only(bottom: context.insets.md),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(context.corners.lg),
        border: Border.all(color: colors.textSecondary.withValues(alpha: 0.12)),
        boxShadow: context.shadows.low,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          _Row(
            icon: HugeIcons.strokeRoundedCancel01,
            label: context.l10n.qMistake,
            body: mistake.wrong,
            color: colors.error,
            text: text,
          ),
          _Row(
            icon: HugeIcons.strokeRoundedTick02,
            label: context.l10n.qCorrect,
            body: mistake.right,
            color: colors.success,
            text: text,
          ),
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.icon,
    required this.label,
    required this.body,
    required this.color,
    required this.text,
  });

  final AppIconData icon;
  final String label;
  final String body;
  final Color color;
  final UmrahTextStyles text;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: color.withValues(alpha: 0.07),
      padding: EdgeInsets.all(context.insets.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 30.w,
            height: 30.w,
            margin: EdgeInsets.only(top: 2.h),
            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
            child: Center(
              child: AppIcon(icon, size: 17.w, color: Colors.white),
            ),
          ),
          SizedBox(width: context.insets.sm + 4.w),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: text
                      .small(context, color: color)
                      .copyWith(fontWeight: FontWeight.bold),
                ),
                Text(body, style: text.body(context)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
