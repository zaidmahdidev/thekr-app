import 'package:thekr_app/core/services/remote_config_service.dart';
import 'package:thekr_app/core/localization/app_language.dart';

class LiveStream {
  final String id;
  final String title;
  final String youtubeId;
  final String? description;
  final String? thumbnailUrl;

  const LiveStream({
    required this.id,
    required this.title,
    required this.youtubeId,
    this.description,
    this.thumbnailUrl,
  });

  static List<LiveStream> get all => [
    LiveStream(
      id: 'makkah',
      title: AppLanguage.l10n.qMakkahLiveHolyQuran,
      youtubeId: RemoteConfigService().makkahStreamId,
      description: AppLanguage.l10n.qLiveFromMasjidAlHaram,
    ),
    LiveStream(
      id: 'madinah',
      title: AppLanguage.l10n.qMadinahLiveSunnahChannel,
      youtubeId: RemoteConfigService().madinahStreamId,
      description:
          AppLanguage.l10n.qLiveSunnahChannelFromThe,
    ),
  ];
}
