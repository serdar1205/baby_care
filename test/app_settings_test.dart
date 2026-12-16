import 'package:baby_care/app/seasonal_effects_routes.dart';
import 'package:baby_care/core/result/api_error.dart';
import 'package:baby_care/core/result/api_result.dart';
import 'package:baby_care/core/network/dio_client.dart';
import 'package:baby_care/core/storage/app_prefs.dart';
import 'package:baby_care/features/app_settings/data/app_settings_api.dart';
import 'package:baby_care/features/app_settings/data/app_settings_repository.dart';
import 'package:baby_care/features/app_settings/data/models/app_settings.dart';
import 'package:baby_care/features/app_settings/presentation/state/app_settings_cubit.dart';
import 'package:baby_care/features/app_settings/presentation/widgets/seasonal_effects.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('AppSettings.fromJson', () {
    test('parses the documented response', () {
      final settings = AppSettings.fromJson({
        'data': {'show_subs': false, 'theme': 'new_year'},
      });
      expect(settings.showSubs, isFalse);
      expect(settings.theme, SeasonalTheme.newYear);
    });

    test('maps every admin value', () {
      expect(SeasonalTheme.fromApi('default'), SeasonalTheme.none);
      expect(SeasonalTheme.fromApi('new_year'), SeasonalTheme.newYear);
      expect(SeasonalTheme.fromApi('mart_8'), SeasonalTheme.march8);
    });

    test('falls back to none for unknown or missing theme', () {
      expect(SeasonalTheme.fromApi('halloween'), SeasonalTheme.none);
      expect(SeasonalTheme.fromApi(null), SeasonalTheme.none);
      expect(AppSettings.fromJson({'data': {}}).theme, SeasonalTheme.none);
    });
  });

  group('AppSettingsRepository cache', () {
    Future<AppPreferences> prefsWith(Map<String, Object> values) async {
      SharedPreferences.setMockInitialValues(values);
      return AppPreferences(await SharedPreferences.getInstance());
    }

    test('cached() is no effect before the first fetch', () async {
      final repo = AppSettingsRepository(
        _FakeApi(ApiResult.success(const AppSettings())),
        await prefsWith({}),
      );
      expect(repo.cached().theme, SeasonalTheme.none);
    });

    test('successful fetch saves the theme for the next launch', () async {
      final prefs = await prefsWith({});
      await AppSettingsRepository(
        _FakeApi(
          ApiResult.success(const AppSettings(theme: SeasonalTheme.march8)),
        ),
        prefs,
      ).fetch();

      final nextLaunch = AppSettingsRepository(
        _FakeApi(ApiResult.success(const AppSettings())),
        prefs,
      );
      expect(nextLaunch.cached().theme, SeasonalTheme.march8);
    });

    test('switching back to default clears the cached effect', () async {
      final prefs = await prefsWith({'_seasonalTheme': 'new_year'});
      final repo = AppSettingsRepository(
        _FakeApi(ApiResult.success(const AppSettings())),
        prefs,
      );
      await repo.fetch();
      expect(repo.cached().theme, SeasonalTheme.none);
    });

    test('failed fetch keeps the cached theme', () async {
      final prefs = await prefsWith({'_seasonalTheme': 'new_year'});
      final repo = AppSettingsRepository(
        _FakeApi(
          ApiResult.failure(
            const ApiError(message: 'offline', type: ApiErrorType.network),
          ),
        ),
        prefs,
      );
      await repo.fetch();
      expect(repo.cached().theme, SeasonalTheme.newYear);
    });
  });

  group('AppSettingsCubit', () {
    test('starts from the cached settings', () async {
      final repo = _FakeRepository(ApiResult.success(const AppSettings()))
        ..cachedSettings = const AppSettings(theme: SeasonalTheme.newYear);
      final cubit = AppSettingsCubit(repo);
      expect(cubit.state.theme, SeasonalTheme.newYear);
      await cubit.close();
    });

    test('emits fetched settings on success', () async {
      final cubit = AppSettingsCubit(
        _FakeRepository(
          ApiResult.success(
            const AppSettings(showSubs: true, theme: SeasonalTheme.march8),
          ),
        ),
      );
      await cubit.load();
      expect(
        cubit.state,
        const AppSettings(showSubs: true, theme: SeasonalTheme.march8),
      );
      await cubit.close();
    });

    test('keeps defaults on failure', () async {
      final cubit = AppSettingsCubit(
        _FakeRepository(
          ApiResult.failure(
            const ApiError(message: 'x', type: ApiErrorType.network),
          ),
        ),
      );
      await cubit.load();
      expect(cubit.state, const AppSettings());
      await cubit.close();
    });

    test('retryIfNeeded reloads only until the first success', () async {
      final repo = _FakeRepository.sequence([
        ApiResult.failure(
          const ApiError(message: 'offline', type: ApiErrorType.network),
        ),
        ApiResult.success(const AppSettings(theme: SeasonalTheme.newYear)),
        ApiResult.success(const AppSettings(theme: SeasonalTheme.march8)),
      ]);
      final cubit = AppSettingsCubit(repo);

      await cubit.load();
      expect(cubit.hasLoaded, isFalse);

      await cubit.retryIfNeeded();
      expect(cubit.state.theme, SeasonalTheme.newYear);

      await cubit.retryIfNeeded();
      expect(repo.calls, 2);
      expect(cubit.state.theme, SeasonalTheme.newYear);
      await cubit.close();
    });
  });

  group('isSeasonalEffectHiddenOn', () {
    test('hides on payment webview and full-screen video', () {
      expect(
        isSeasonalEffectHiddenOn(Uri.parse('/subscription/payment/web')),
        isTrue,
      );
      expect(
        isSeasonalEffectHiddenOn(Uri.parse('/media/play-video/12')),
        isTrue,
      );
    });

    test('shows on regular screens', () {
      for (final path in [
        '/home',
        '/articles/5',
        '/media/video/files/3',
        '/subscription/payment',
      ]) {
        expect(
          isSeasonalEffectHiddenOn(Uri.parse(path)),
          isFalse,
          reason: path,
        );
      }
    });
  });

  group('SeasonalEffects', () {
    final painter = find.descendant(
      of: find.byType(SeasonalEffects),
      matching: find.byType(CustomPaint),
    );

    Widget host(SeasonalEffects child) =>
        Directionality(textDirection: TextDirection.ltr, child: child);

    testWidgets('renders nothing for none', (tester) async {
      await tester.pumpWidget(
        host(const SeasonalEffects(theme: SeasonalTheme.none)),
      );
      expect(painter, findsNothing);
    });

    for (final theme in [SeasonalTheme.newYear, SeasonalTheme.march8]) {
      testWidgets('animates without errors for $theme', (tester) async {
        await tester.pumpWidget(host(SeasonalEffects(theme: theme)));
        await tester.pump(const Duration(seconds: 1));
        await tester.pump(const Duration(seconds: 1));
        expect(painter, findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }

    testWidgets('runs continuously by default', (tester) async {
      await tester.pumpWidget(
        host(const SeasonalEffects(theme: SeasonalTheme.newYear)),
      );
      await tester.pump(const Duration(minutes: 10));
      await tester.pump(const Duration(seconds: 1));
      expect(painter, findsOneWidget);
      expect(tester.binding.hasScheduledFrame, isTrue);
    });

    testWidgets('stops after the play duration', (tester) async {
      await tester.pumpWidget(
        host(
          const SeasonalEffects(
            theme: SeasonalTheme.newYear,
            playDuration: Duration(seconds: 5),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 4));
      expect(painter, findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      expect(painter, findsNothing);
      expect(tester.binding.hasScheduledFrame, isFalse);
    });

    testWidgets('paused time does not count toward the play duration', (
      tester,
    ) async {
      Future<void> pumpEffect({required bool isPaused}) => tester.pumpWidget(
        host(
          SeasonalEffects(
            theme: SeasonalTheme.newYear,
            isPaused: isPaused,
            playDuration: const Duration(seconds: 5),
          ),
        ),
      );

      await pumpEffect(isPaused: false);
      await tester.pump(const Duration(seconds: 3));

      await pumpEffect(isPaused: true);
      expect(painter, findsNothing);
      await tester.pump(const Duration(seconds: 30));

      await pumpEffect(isPaused: false);
      await tester.pump(const Duration(seconds: 1));
      expect(painter, findsOneWidget);

      await tester.pump(const Duration(seconds: 2));
      await tester.pump();
      expect(painter, findsNothing);
    });
  });
}

class _FakeRepository implements AppSettingsRepository {
  _FakeRepository(ApiResult<AppSettings> result) : _results = [result];

  _FakeRepository.sequence(this._results);

  final List<ApiResult<AppSettings>> _results;
  AppSettings cachedSettings = const AppSettings();
  int calls = 0;

  @override
  AppSettingsApi get api => throw UnimplementedError();

  @override
  AppPreferences get prefs => throw UnimplementedError();

  @override
  AppSettings cached() => cachedSettings;

  @override
  Future<ApiResult<AppSettings>> fetch() async {
    final result = _results[calls.clamp(0, _results.length - 1)];
    calls++;
    return result;
  }
}

class _FakeApi implements AppSettingsApi {
  _FakeApi(this.result);

  final ApiResult<AppSettings> result;

  @override
  DioClient get client => throw UnimplementedError();

  @override
  Future<ApiResult<AppSettings>> fetch() async => result;
}
