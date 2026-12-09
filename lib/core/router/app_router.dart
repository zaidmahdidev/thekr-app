import 'package:auto_route/auto_route.dart';
import 'package:collection/collection.dart';
import 'package:flutter/foundation.dart';
import 'package:thekr_app/features/home/screens/home_screen.dart';
import 'package:thekr_app/features/azkar/screens/azkar_screen.dart';
import 'package:thekr_app/features/azkar/screens/azkar_details_screen.dart';
import 'package:thekr_app/features/husn_al_muslim/screens/husn_al_muslim_screen.dart';
import 'package:thekr_app/features/husn_al_muslim/screens/husn_al_muslim_details_screen.dart';
import 'package:thekr_app/features/asma_allah/screens/asma_allah_screen.dart';
import 'package:thekr_app/features/hadith/screens/hadith_nawawi.dart';
import 'package:thekr_app/features/prophets_stories/models/prophet_story.dart';
import 'package:thekr_app/features/qiblah/screens/qiblah_screen.dart';
import 'package:thekr_app/features/quran/screens/quran_screen.dart';
import 'package:thekr_app/features/mushaf/screens/mushaf_screen.dart';
import 'package:thekr_app/features/settings/screens/settings_screen.dart';
import 'package:thekr_app/features/live_stream/screens/live_stream_screen.dart';
import 'package:thekr_app/features/radio/screens/radio_screen.dart';
import 'package:thekr_app/features/hajj/screens/hajj_screen.dart';
import 'package:thekr_app/features/hajj/screens/hajj_intro_screen.dart';
import 'package:thekr_app/features/hajj/screens/hajj_types_screen.dart';
import 'package:thekr_app/features/hajj/screens/hajj_day_screen.dart';
import 'package:thekr_app/features/hajj/screens/hajj_special_screen.dart';
import 'package:thekr_app/features/hajj/screens/hajj_mistakes_screen.dart';
import 'package:thekr_app/features/hajj/screens/hajj_checklist_screen.dart';
import 'package:thekr_app/features/hajj/screens/hajj_permit_screen.dart';
import 'package:thekr_app/features/umrah/screens/umrah_screen.dart';
import 'package:thekr_app/features/umrah/screens/umrah_step_screen.dart';
import 'package:thekr_app/features/umrah/screens/umrah_intro_screen.dart';
import 'package:thekr_app/features/umrah/screens/umrah_mistakes_screen.dart';
import 'package:thekr_app/features/umrah/screens/umrah_miqat_screen.dart';
import 'package:thekr_app/features/umrah/screens/umrah_prohibitions_screen.dart';
import 'package:thekr_app/features/umrah/screens/umrah_checklist_screen.dart';
import 'package:thekr_app/features/prophets_stories/screens/prophets_list_screen.dart';
import 'package:thekr_app/features/prophets_stories/screens/prophet_details_screen.dart';
import 'package:thekr_app/features/misbaha/screens/misbaha_screen.dart';
import 'package:thekr_app/features/settings/screens/customize_share_card_screen.dart';
import 'package:thekr_app/features/settings/screens/customize_home_layout_screen.dart';
import 'package:thekr_app/features/azkar/screens/user_azkar_screen.dart';
import 'package:thekr_app/features/settings/screens/athan_settings_screen.dart';
import 'package:thekr_app/features/calendar/screens/calendar_screen.dart';
import 'package:thekr_app/features/habit_tracker/screens/habit_tracker_screen.dart';
import 'package:thekr_app/features/prayer_times/screens/prayer_times_screen.dart';
import 'package:thekr_app/features/prayer_times/screens/prayer_calc_settings_screen.dart';

part 'app_router.gr.dart';

@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => [
    AutoRoute(page: HomeRoute.page, initial: true),
    AutoRoute(page: AzkarRoute.page),
    AutoRoute(page: AzkarListRoute.page),
    AutoRoute(page: HusinAlMuslimRoute.page),
    AutoRoute(page: HusinAlMuslimDetailsRoute.page),
    AutoRoute(page: AsmaAllahRoute.page),
    AutoRoute(page: HadithNawawiRoute.page),
    AutoRoute(page: QiblahRoute.page),
    AutoRoute(page: QuranRoute.page),
    AutoRoute(page: MushafRoute.page),
    AutoRoute(page: SettingsRoute.page),
    AutoRoute(page: LiveStreamRoute.page),
    AutoRoute(page: RadioRoute.page),
    AutoRoute(page: HajjRoute.page),
    AutoRoute(page: HajjIntroRoute.page),
    AutoRoute(page: HajjTypesRoute.page),
    AutoRoute(page: HajjDayRoute.page),
    AutoRoute(page: HajjSpecialRoute.page),
    AutoRoute(page: HajjMistakesRoute.page),
    AutoRoute(page: HajjChecklistRoute.page),
    AutoRoute(page: HajjPermitRoute.page),
    AutoRoute(page: UmrahRoute.page),
    AutoRoute(page: UmrahStepRoute.page),
    AutoRoute(page: UmrahIntroRoute.page),
    AutoRoute(page: UmrahMistakesRoute.page),
    AutoRoute(page: UmrahMiqatRoute.page),
    AutoRoute(page: UmrahProhibitionsRoute.page),
    AutoRoute(page: UmrahChecklistRoute.page),
    AutoRoute(page: ProphetsListRoute.page),
    AutoRoute(page: ProphetDetailsRoute.page),
    AutoRoute(page: MisbahaRoute.page),
    AutoRoute(page: CustomizeHomeLayoutRoute.page),
    AutoRoute(page: CustomizeShareCardRoute.page),
    AutoRoute(page: UserAzkarRoute.page),
    AutoRoute(page: AthanSettingsRoute.page),
    AutoRoute(page: CalendarRoute.page),
    AutoRoute(page: HabitTrackerRoute.page),
    AutoRoute(page: PrayerTimesRoute.page),
    AutoRoute(page: PrayerCalcSettingsRoute.page),
  ];
}
