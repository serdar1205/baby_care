import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/storage/app_prefs.dart';
import 'package:baby_care/core/storage/secure_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum AppLanguage { turkmen, russian }

class LanguageCubit extends Cubit<Locale> {
  LanguageCubit() : super(Locale(locator<AppPreferences>().languageCode()));

  Future<void> setLanguage(AppLanguage language) async {
    final locale = language == AppLanguage.russian
        ? const Locale('ru')
        : const Locale('tr');

    if (state.languageCode == locale.languageCode) return;

    // Primary persistence: SharedPreferences
    await locator<AppPreferences>().setLanguageCode(locale.languageCode);
    // Keep API Lang header in sync (interceptor still reads SecureStorage)
    await locator<SecureStorage>().setLanguage(locale.languageCode);

    emit(locale);
  }

  AppLanguage get currentLanguage =>
      state.languageCode == 'ru' ? AppLanguage.russian : AppLanguage.turkmen;
}
