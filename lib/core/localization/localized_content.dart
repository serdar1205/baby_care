import 'package:baby_care/app/locator.dart';
import 'package:baby_care/core/states/language_cubit.dart';

/// Current UI language prefers Russian content when `true`.
bool contentPreferRussian() {
  try {
    if (!locator.isRegistered<LanguageCubit>()) return false;
    return locator<LanguageCubit>().state.languageCode == 'ru';
  } catch (_) {
    return false;
  }
}

String? _nonEmpty(dynamic value) {
  if (value == null) return null;
  final text = value.toString().trim();
  return text.isEmpty ? null : text;
}

/// Picks localized text:
/// - Russian UI: `ru` if filled, else `tm`, else `fallback`
/// - Turkmen UI: `tm` if filled, else `ru`, else `fallback`
String localizedContent({
  dynamic ru,
  dynamic tm,
  dynamic fallback,
  bool? preferRussian,
}) {
  final preferRu = preferRussian ?? contentPreferRussian();
  final ruText = _nonEmpty(ru);
  final tmText = _nonEmpty(tm);
  final fallbackText = _nonEmpty(fallback) ?? '';

  if (preferRu) {
    return ruText ?? tmText ?? fallbackText;
  }
  return tmText ?? ruText ?? fallbackText;
}

/// Reads first non-empty value among [keys] from [json].
String? jsonLocalizedRaw(Map<dynamic, dynamic> json, List<String> keys) {
  for (final key in keys) {
    final value = _nonEmpty(json[key]);
    if (value != null) return value;
  }
  return null;
}

/// Resolves a content field that may arrive as:
/// - `title` / `description` (already localized by `Lang` header), and/or
/// - `title_ru` + `title_tm` / `description_ru` + `description_tm`
String localizedJsonField(
  Map<dynamic, dynamic> json, {
  required String baseKey,
  bool? preferRussian,
}) {
  return localizedContent(
    ru: jsonLocalizedRaw(json, ['${baseKey}_ru', '${baseKey}Ru']),
    tm: jsonLocalizedRaw(json, ['${baseKey}_tm', '${baseKey}Tm']),
    fallback: json[baseKey],
    preferRussian: preferRussian,
  );
}
