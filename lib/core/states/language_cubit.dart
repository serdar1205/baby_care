import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/storage/secure_storage.dart';
import 'package:flutter/material.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';

enum AppLanguage {turkmen, russian }

class LanguageCubit extends HydratedCubit<Locale> {
  LanguageCubit() : super(const Locale('tr'));

  void setLanguage(AppLanguage language) async {
    late final Locale locale;

    switch (language) {
      case AppLanguage.turkmen:
        locale = const Locale('tr'); // UI язык
        break;
      case AppLanguage.russian:
        locale = const Locale('ru');
        break;
    }

    await locator<SecureStorage>()
        .setLanguage(locale.languageCode);

    emit(locale);
  }

  @override
  Locale fromJson(Map<String, dynamic> json) {
    final code = json['code'] as String?;
    return Locale(code ?? 'tr');
  }

  @override
  Map<String, dynamic> toJson(Locale state) {
    return {'code': state.languageCode};
  }
}


// class LanguageCubit extends HydratedCubit<Locale> {
//   LanguageCubit() : super(const Locale('tr'));
//
//
//
//   void setLanguage(AppLanguage language)async  {
//     switch (language) {
//       case AppLanguage.turkmen:
//
//         emit(const Locale('tr'));
//         break;
//       case AppLanguage.russian:
//         emit(const Locale('ru'));
//         break;
//     }
//   }
//
//   @override
//   Locale? fromJson(Map<String, dynamic> json) {
//     final code = json['code'] as String?;
//     if (code == null) return const Locale('tr');
//     return Locale(code);
//   }
//
//   @override
//   Map<String, dynamic>? toJson(Locale state) {
//     return {'code': state.languageCode};
//   }
// }


// class LanguageCubit extends HydratedCubit<Locale> {
//   LanguageCubit() : super(_getLocale(AppLanguage.turkmen));
//
//   static String selectedTitle = 'Turkmen';
//
//   void setLanguage(AppLanguage language) {
//     emit(_getLocale(language));
//   }
//
//   static Locale _getLocale(AppLanguage language) {
//     switch (language) {
//       case AppLanguage.turkmen:
//         selectedTitle = 'Türkmen';
//         return const Locale('tr');
//       case AppLanguage.russian:
//         selectedTitle = 'Русский';
//         return const Locale('ru');
//     }
//   }
//
//   @override
//   Locale fromJson(Map<String, dynamic> json) {
//     try {
//       final language = AppLanguage.values[json['language'] as int];
//       return _getLocale(language);
//     } catch (e) {
//       return const Locale('tr');
//     }
//   }
//
//   @override
//   Map<String, dynamic> toJson(Locale state) {
//     final languageIndex = _getAppLanguageIndex(state);
//     return {'language': languageIndex};
//   }
//
//   int _getAppLanguageIndex(Locale locale) {
//     switch (locale.languageCode) {
//       case 'tr':
//         return AppLanguage.turkmen.index;
//       case 'ru':
//         return AppLanguage.russian.index;
//       default:
//         return AppLanguage.turkmen.index;
//     }
//   }
// }