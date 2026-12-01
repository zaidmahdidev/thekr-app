import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thekr_app/core/services/cache_helper.dart';
import 'package:thekr_app/core/theme/app_theme.dart';
import 'package:thekr_app/features/settings/models/athan_voice.dart';
import 'package:thekr_app/features/settings/providers/athan_voice_provider.dart';
import 'package:thekr_app/features/settings/providers/settings_provider.dart';
import 'package:thekr_app/features/settings/services/athan_preview_player.dart';
import 'package:thekr_app/features/settings/widgets/athan_voice_sheet.dart';
import 'package:thekr_app/features/sync/services/sync_rules.dart';

class _FakePlayer implements AthanPreviewPlayer {
  final ValueNotifier<String?> _playing = ValueNotifier<String?>(null);
  final List<String> started = [];

  @override
  ValueListenable<String?> get playing => _playing;

  @override
  Future<void> toggle(AthanVoice voice) async {
    if (_playing.value == voice.id) {
      _playing.value = null;
    } else {
      started.add(voice.id);
      _playing.value = voice.id;
    }
  }

  @override
  Future<void> stop() async => _playing.value = null;

  @override
  void dispose() {}
}

void main() {
  group('the catalog', () {
    test('every voice has its own id and a recording in the app', () {
      final ids = athanVoices.map((v) => v.id).toSet();
      expect(ids.length, athanVoices.length);
      for (final voice in athanVoices) {
        expect(
          RegExp(r'^[a-z0-9_]+$').hasMatch(voice.rawName),
          true,
          reason: 'Android raw names are lowercase letters, digits, _',
        );
        final files = Directory('android/app/src/main/res/raw')
            .listSync()
            .map((f) => f.uri.pathSegments.last.split('.').first);
        expect(files, contains(voice.rawName), reason: voice.id);
      }
    });

    test('no two voices are the same file', () {
      final seen = <int, String>{};
      for (final voice in athanVoices) {
        final file = Directory('android/app/src/main/res/raw')
            .listSync()
            .whereType<File>()
            .firstWhere((f) => f.uri.pathSegments.last.startsWith('${voice.rawName}.'));
        final bytes = file.readAsBytesSync();
        final hash = Object.hashAll(bytes);
        expect(seen[hash], isNull, reason: '${voice.id} = ${seen[hash]}');
        seen[hash] = voice.id;
      }
    });

    group('on iPhone', () {
      /// The length of a .caf with fixed-size packets (IMA4), read from its
      /// header: a notification sound longer than 30 seconds is not played.
      double cafSeconds(File file) {
        final bytes = file.readAsBytesSync();
        final data = ByteData.sublistView(bytes);
        expect(String.fromCharCodes(bytes.sublist(0, 4)), 'caff');
        var offset = 8;
        double? sampleRate;
        int? bytesPerPacket, framesPerPacket;
        while (offset + 12 <= bytes.length) {
          final type = String.fromCharCodes(bytes.sublist(offset, offset + 4));
          final size = data.getInt64(offset + 4);
          final body = offset + 12;
          if (type == 'desc') {
            sampleRate = data.getFloat64(body);
            bytesPerPacket = data.getUint32(body + 16);
            framesPerPacket = data.getUint32(body + 20);
          } else if (type == 'data') {
            // 4 bytes of edit count, then the packets
            final packets = (size - 4) ~/ bytesPerPacket!;
            return packets * framesPerPacket! / sampleRate!;
          }
          offset = body + size;
        }
        fail('no audio in ${file.path}');
      }

      test('every voice has a clip under 30 seconds in the app', () {
        for (final voice in athanVoices) {
          final file = File('ios/Runner/${voice.iosSound}');
          expect(file.existsSync(), true, reason: voice.iosSound);
          final seconds = cafSeconds(file);
          expect(seconds, lessThan(30), reason: voice.iosSound);
          expect(seconds, greaterThan(5), reason: voice.iosSound);
        }
      });

      test('the "send blessings on the Prophet" sound is there too', () {
        final file = File('ios/Runner/durood.caf');
        expect(file.existsSync(), true);
        expect(cafSeconds(file), lessThan(30));
        final project = File('ios/Runner.xcodeproj/project.pbxproj')
            .readAsStringSync();
        expect(project, contains('durood.caf in Resources */,'));
        // and the notification asks for the file that exists
        final code = File('lib/core/services/notification_service.dart')
            .readAsStringSync();
        expect(code, contains("sound: 'durood.caf'"));
        expect(code, isNot(contains('durood.aiff')));
      });

      test('the clips are part of the Xcode project', () {
        final project = File('ios/Runner.xcodeproj/project.pbxproj')
            .readAsStringSync();
        for (final voice in athanVoices) {
          // a file reference, and a line in the resources of the app
          expect(project, contains('${voice.iosSound} */ = {isa = PBXFileReference'));
          expect(project, contains('${voice.iosSound} in Resources */,'));
        }
      });
    });

    test('the first voice keeps the channel the app always had', () {
      expect(athanVoices.first.channelId, 'athan_channel');
      expect(
        const AthanVoice(id: 'abc', name: 'x', rawName: 'athan_abc').channelId,
        'athan_channel_abc',
      );
    });

    test('an unknown or missing choice falls back to the first voice', () {
      expect(athanVoiceById(null), athanVoices.first);
      expect(athanVoiceById('no_such_voice'), athanVoices.first);
    });

    test('the choice goes into the backup', () {
      expect(SyncRules.kindOf(athanVoiceKey), isNotNull);
    });
  });

  group('choosing', () {
    test('the choice is saved, and the alarms are set again', () async {
      SharedPreferences.setMockInitialValues({});
      await CacheHelper.init();
      var rescheduled = 0;
      final notifier = AthanVoiceNotifier(
        reschedule: () async => rescheduled++,
      );
      const other = AthanVoice(id: 'other', name: 'آخر', rawName: 'athan');

      await notifier.select(other);
      expect(notifier.state.id, 'other');
      expect(CacheHelper.getData(key: athanVoiceKey), 'other');
      expect(rescheduled, 1);

      await notifier.select(other); // the same one again: nothing to do
      expect(rescheduled, 1);
    });

    test('a saved choice is read at start', () async {
      SharedPreferences.setMockInitialValues({athanVoiceKey: 'default'});
      await CacheHelper.init();
      expect(AthanVoiceNotifier().state, athanVoices.first);
    });
  });

  testWidgets('the sheet does not fill the page, and its list scrolls', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await CacheHelper.init();
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          athanPreviewProvider.overrideWithValue(_FakePlayer()),
          athanVoiceProvider.overrideWith(
            (ref) => AthanVoiceNotifier(reschedule: () async {}),
          ),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, __) => MaterialApp(
            theme: AppTheme.light(AppThemeType.defaultTheme),
            home: Consumer(
              builder: (context, ref, _) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => showAthanVoiceSheet(context, ref),
                    child: const Text('open'),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    // The sheet leaves the top of the page free.
    final sheetTop = tester.getTopLeft(find.byType(AthanVoiceList)).dy;
    expect(sheetTop, greaterThan(640 * 0.25));

    // The last voice is below the fold at first, and the list scrolls to it.
    final last = athanVoices.last.name;
    await tester.dragUntilVisible(
      find.text(last),
      find.byType(ListView),
      const Offset(0, -80),
    );
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
    expect(find.text(last), findsOneWidget);
  });

  testWidgets('the sheet lists the voices and plays one on request', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    await CacheHelper.init();
    tester.view.physicalSize = const Size(360, 780);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final player = _FakePlayer();
    var rescheduled = 0;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          athanPreviewProvider.overrideWithValue(player),
          athanVoiceProvider.overrideWith(
            (ref) => AthanVoiceNotifier(reschedule: () async => rescheduled++),
          ),
        ],
        child: ScreenUtilInit(
          designSize: const Size(375, 812),
          builder: (_, __) => MaterialApp(
            theme: AppTheme.light(AppThemeType.defaultTheme),
            home: const Scaffold(body: SingleChildScrollView(child: AthanVoiceList())),
          ),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.text(athanVoices.first.name), findsOneWidget);
    await tester.tap(find.byTooltip('استماع').first);
    await tester.pump();
    expect(player.started, [athanVoices.first.id]);
    expect(find.byTooltip('إيقاف'), findsOneWidget); // now it can be stopped

    await tester.tap(find.byTooltip('إيقاف'));
    await tester.pump();
    expect(find.byTooltip('استماع'), findsNWidgets(athanVoices.length));

    // Tapping another row chooses it, and the alarms are set again.
    final other = athanVoices[1];
    await tester.tap(find.text(other.name));
    await tester.pump();
    expect(rescheduled, 1);
    expect(CacheHelper.getData(key: athanVoiceKey), other.id);
  });
}
