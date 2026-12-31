import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:thekr_app/core/extensions/theme_extension.dart';
import 'package:thekr_app/core/router/app_router.dart';
import 'package:thekr_app/core/services/share_service.dart';
import 'package:thekr_app/core/widgets/app_icon.dart';
import 'package:thekr_app/core/widgets/widgets.dart';
import 'package:thekr_app/features/umrah/providers/umrah_text.dart';
import 'package:thekr_app/features/umrah/widgets/umrah_disclaimer.dart';
import 'package:thekr_app/features/umrah/widgets/umrah_font_actions.dart';
import 'package:thekr_app/features/umrah/widgets/umrah_hero.dart';
import 'package:thekr_app/features/umrah/widgets/umrah_menu_tile.dart';
import 'package:thekr_app/features/umrah/widgets/umrah_section_title.dart';
import '../data/hajj_summary.dart';
import '../widgets/hajj_overview_strip.dart';
import 'package:thekr_app/core/extensions/l10n_extension.dart';
import 'package:thekr_app/core/widgets/arabic_only_notice.dart';

/// Home of the Hajj guide. A reference to read before the trip: the six stages
/// at a glance, then the sections that explain the rest.
@RoutePage()
class HajjScreen extends ConsumerWidget {
  const HajjScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.colors;
    final text = ref.watch(umrahTextProvider);

    return AppScaffold(
      appBar: BaseAppBar(title: context.l10n.qHajjGuide, actions: umrahFontActions(ref)),
      body: ListView(
        physics: const BouncingScrollPhysics(),
        padding: EdgeInsets.fromLTRB(
          context.insets.md,
          context.insets.sm,
          context.insets.md,
          context.insets.lg + MediaQuery.paddingOf(context).bottom,
        ),
        children: [
          const ArabicOnlyNotice(),
          UmrahHero(
            title: context.l10n.qLearnHajjBeforeYouTravel,
            subtitle:
                context.l10n.qASimpleReferenceForAll,
            tip:
                context.l10n.qReadItAtHomeAt,
          ),
          SizedBox(height: context.insets.lg),
          UmrahSectionTitle(context.l10n.qFirstStep),
          SizedBox(height: context.insets.md),
          // The type of Hajj decides what the pilgrim does from the miqat on,
          // so it comes before everything else.
          UmrahMenuTile(
            icon: HugeIcons.strokeRoundedStar,
            title: context.l10n.qChooseYourTypeOfHajj,
            subtitle: context.l10n.qTamattuQiranOrIfradIt,
            color: colors.secondary,
            onTap: () => context.router.push(const HajjTypesRoute()),
          ),
          SizedBox(height: context.insets.md),
          UmrahSectionTitle(context.l10n.qHajjAtAGlance),
          SizedBox(height: context.insets.sm),
          Text(
            context.l10n.qTheseAreTheStagesOf,
            style: text.small(context, color: colors.textSecondary),
          ),
          SizedBox(height: context.insets.md),
          HajjOverviewStrip(
            onOpen: (day) =>
                context.router.push(HajjDayRoute(dayNumber: day.number)),
          ),
          SizedBox(height: context.insets.lg),
          UmrahSectionTitle(context.l10n.qLearnMore),
          SizedBox(height: context.insets.md),
          UmrahMenuTile(
            icon: HugeIcons.strokeRoundedBook02,
            title: context.l10n.qAboutHajj,
            subtitle: context.l10n.qItsRulingVirtuePillarsAnd,
            color: colors.primary,
            onTap: () => context.router.push(const HajjIntroRoute()),
          ),
          UmrahMenuTile(
            icon: HugeIcons.strokeRoundedPassport,
            title: context.l10n.qPermitAndRegistration,
            subtitle: context.l10n.qWhatYouNeedBeforeBooking,
            color: colors.primary,
            onTap: () => context.router.push(const HajjPermitRoute()),
          ),
          UmrahMenuTile(
            icon: HugeIcons.strokeRoundedLocation01,
            title: context.l10n.qWhereDoIEnterIhram,
            subtitle: context.l10n.qTheMiqatForWhereYou,
            color: colors.primary,
            onTap: () => context.router.push(const UmrahMiqatRoute()),
          ),
          UmrahMenuTile(
            icon: HugeIcons.strokeRoundedAlert02,
            title: context.l10n.qIhramProhibitions,
            subtitle: context.l10n.qWhatIsForbiddenInIhram,
            color: colors.error,
            onTap: () => context.router.push(const UmrahProhibitionsRoute()),
          ),
          UmrahMenuTile(
            icon: HugeIcons.strokeRoundedUserMultiple,
            title: context.l10n.qSpecialRulingsAndFidya,
            subtitle: context.l10n.qWomenTheSickTheSacrifice,
            color: colors.secondary,
            onTap: () => context.router.push(const HajjSpecialRoute()),
          ),
          UmrahMenuTile(
            icon: HugeIcons.strokeRoundedCheckmarkCircle02,
            title: context.l10n.qCommonMistakes,
            subtitle: context.l10n.qMistakesManyPeopleMakeAnd,
            color: colors.success,
            onTap: () => context.router.push(const HajjMistakesRoute()),
          ),
          UmrahMenuTile(
            icon: HugeIcons.strokeRoundedBackpack01,
            title: context.l10n.qPackingList,
            subtitle: context.l10n.qWhatToTakeBeforeYou,
            color: colors.secondary,
            onTap: () => context.router.push(const HajjChecklistRoute()),
          ),
          SizedBox(height: context.insets.sm),
          SizedBox(
            height: 52.h,
            child: OutlinedButton.icon(
              onPressed: () =>
                  ShareService.shareAsText(context, HajjSummary.build(), null),
              icon: const AppIcon(HugeIcons.strokeRoundedShare08),
              label: Text(context.l10n.qShareAPrintableSummary),
              style: OutlinedButton.styleFrom(
                foregroundColor: colors.primary,
                side: BorderSide(color: colors.primary.withValues(alpha: 0.5)),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(context.corners.xl),
                ),
              ),
            ),
          ),
          SizedBox(height: context.insets.lg),
          const UmrahDisclaimer(),
        ],
      ),
    );
  }
}
