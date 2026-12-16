import 'package:baby_care/features/app_settings/data/app_settings_repository.dart';
import 'package:baby_care/features/app_settings/data/models/app_settings.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Holds the remote app settings. Starts from the last cached settings (or
/// defaults: no seasonal effect) and keeps them on failure: the settings are
/// cosmetic and must never block or break the UI.
class AppSettingsCubit extends Cubit<AppSettings> {
  AppSettingsCubit(this.repository) : super(repository.cached());

  final AppSettingsRepository repository;

  bool _hasLoaded = false;
  bool _isLoading = false;

  bool get hasLoaded => _hasLoaded;

  Future<void> load() async {
    if (_isLoading) return;
    _isLoading = true;
    try {
      final result = await repository.fetch();
      if (isClosed) return;
      final settings = result.data;
      if (result.isFailure || settings == null) return;
      _hasLoaded = true;
      emit(settings);
    } finally {
      _isLoading = false;
    }
  }

  /// Retries only if no successful load happened yet (e.g. the app started
  /// offline). Call when connectivity is restored.
  Future<void> retryIfNeeded() async {
    if (_hasLoaded) return;
    await load();
  }
}
