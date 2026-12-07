# Localization

This document describes how localization works in the Baby Care app, how to use it in code, and how to add new strings or new locales.

## Overview

The app uses **Flutter's gen-l10n** (generated localizations) with ARB (Application Resource Bundle) files. All source strings live in `lib/l10n/`; the tooling generates Dart classes that widgets use at runtime.

- **Supported locales:** `en` (English), `ru` (Russian), `tr` (Turkmen). The in-app language switcher currently offers only **Turkmen** and **Russian**; English is generated and supported by the system but not selectable in the UI.
- **Template locale:** New keys are defined in the **template** ARB file first; the template for this project is **Turkmen** (`app_tr.arb`).

### Key files

| Purpose | Path |
|--------|------|
| Gen-l10n config | [lib/l10n.yaml](lib/l10n.yaml) |
| ARB sources | [lib/l10n/app_en.arb](lib/l10n/app_en.arb), [lib/l10n/app_ru.arb](lib/l10n/app_ru.arb), [lib/l10n/app_tr.arb](lib/l10n/app_tr.arb) |
| Generated (do not edit) | [lib/l10n/app_localizations.dart](lib/l10n/app_localizations.dart), `app_localizations_en.dart`, `app_localizations_ru.dart`, `app_localizations_tr.dart` |
| Error message helper | [lib/l10n/error_message_helper.dart](lib/l10n/error_message_helper.dart) |
| Locale state | [lib/core/states/language_cubit.dart](lib/core/states/language_cubit.dart) |
| App wiring | [lib/app/app.dart](lib/app/app.dart) (delegates, supportedLocales, locale from cubit) |

### How it fits together

```mermaid
flowchart LR
  ARB[ARB files]
  Gen[flutter gen-l10n]
  AppLoc[AppLocalizations]
  App[App locale]
  LangCubit[LanguageCubit]
  UI[Widgets]
  ARB --> Gen
  Gen --> AppLoc
  LangCubit --> App
  App --> AppLoc
  AppLoc --> UI
  UI -->|"of(context)"| AppLoc
```

The app's `MaterialApp` gets `locale` from `LanguageCubit` and uses `AppLocalizations.localizationsDelegates` and `AppLocalizations.supportedLocales`. Widgets obtain strings via `AppLocalizations.of(context)`; no need to pass localizations down manually.

---

## How to use localization in the app

### Getting the instance

In any widget with a `BuildContext`:

```dart
import 'package:baby_care/l10n/app_localizations.dart';

// In your build method or other context-aware code:
final l10n = AppLocalizations.of(context)!;
```

Use `l10n` for all localized strings in that widget (or pass `l10n` to child widgets if you prefer).

### Simple strings

Access getters that correspond to ARB keys (snake_case in ARB becomes getter names as-is):

```dart
Text(l10n.app_name)
Text(l10n.home_title)
AppBar(title: Text(l10n.articles_title))
```

### Parameterized strings (placeholders)

Some strings take parameters, e.g. search query or validation limits. In the ARB they use `{paramName}` and an `@key` block to declare placeholders. In code you call a method:

```dart
// ARB: "search_title_with_query": "Search: {query}"
l10n.search_title_with_query(query)

// ARB: "validation_min_value": "At least {min}"
l10n.validation_min_value(min)
```

The generated method typically takes `Object` for each placeholder; pass `String`, `int`, etc. as needed.

### Error messages

For API/error states, use the **error message helper** so the correct localized message is shown (e.g. connection error vs auth error):

```dart
import 'package:baby_care/l10n/error_message_helper.dart';

// Prefer this when you have an error type:
final text = l10n.errorForType(state.errorType);

// Fallback when you don't have a specific type:
final text = l10n.error_message;
```

`errorForType` maps `ApiErrorType` to keys such as `error_connection`, `error_auth`, `error_server`, etc., so users see consistent, translated messages.

### Where the locale comes from

The active locale is the state of `LanguageCubit` (persisted via HydratedBloc and `SecureStorage`). The app does not pass `AppLocalizations` down the tree; it only sets `MaterialApp.locale` and the standard `localizationsDelegates`. Flutter then resolves `AppLocalizations.of(context)` to the correct language based on that locale.

---

## How to add new strings

1. **Add the key and value to all three ARB files:**  
   [lib/l10n/app_tr.arb](lib/l10n/app_tr.arb) (template), [lib/l10n/app_en.arb](lib/l10n/app_en.arb), [lib/l10n/app_ru.arb](lib/l10n/app_ru.arb).  
   Keep keys identical across files; only the translated values differ.

2. **If the string has placeholders**, in the **template** ARB (`app_tr.arb`) add a metadata block right after the entry:
   ```json
   "my_key_with_param": "Some text {param}",
   "@my_key_with_param": {
     "placeholders": {
       "param": {
         "type": "Object"
       }
     }
   }
   ```
   Other ARB files only need the string with the same `{param}` name; the generator uses the template for the method signature.

3. **Run code generation:**
   ```bash
   flutter gen-l10n
   ```
   Or:
   ```bash
   flutter pub get
   ```
   (Code generation runs when `pubspec.yaml` has `generate: true` and the config is in `l10n.yaml`.)

4. **Use in code:**  
   `l10n.my_new_key` or `l10n.my_key_with_param(value)`.

**Convention:** Use semantic keys (e.g. `auth_enter_phone`, `error_connection`) and keep the same set of keys in every ARB file to avoid missing translations or generation errors.

---

## How to add a new locale

1. **Create a new ARB file** in `lib/l10n/`, e.g. `app_xx.arb`, with:
   - `"@@locale": "xx"` at the top
   - The **full set of keys** that exist in the template (`app_tr.arb`), with translated values. Copy the structure from another locale and translate.

2. **Run code generation:**
   ```bash
   flutter gen-l10n
   ```
   This will generate `app_localizations_xx.dart` and register the new locale in `lookupAppLocalizations` and `AppLocalizations.supportedLocales`.

3. **Wire the locale into the app:**
   - In [lib/core/states/language_cubit.dart](lib/core/states/language_cubit.dart): add a new value to the `AppLanguage` enum and a `case` in `setLanguage` that emits `Locale('xx')` and calls `SecureStorage.setLanguage(locale.languageCode)`.
   - In [lib/features/auth/presentation/pages/language_selection_page.dart](lib/features/auth/presentation/pages/language_selection_page.dart): add a new option that calls `context.read<LanguageCubit>().setLanguage(AppLanguage.newValue)`.
   - If the profile or settings screen has a language switcher (e.g. [lib/features/profile/presentation/pages/profile_page.dart](lib/features/profile/presentation/pages/profile_page.dart)), add the same option there so users can switch to the new language after onboarding.

---

## Short reference

- **ARB placeholder types:** For simple interpolation, `"type": "Object"` is common; the generated method takes `Object` and callers typically pass `String` or `int`.
- **Keys:** Prefer semantic, namespaced keys (e.g. `auth_*`, `error_*`, `validation_*`) and keep keys in sync across all ARB files.
- **Generated files:** Do not edit `app_localizations.dart` or `app_localizations_*.dart` by hand; they are overwritten by `flutter gen-l10n`.
