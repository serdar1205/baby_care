import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
    Locale('tr')
  ];

  /// No description provided for @app_name.
  ///
  /// In en, this message translates to:
  /// **'Baby Care'**
  String get app_name;

  /// No description provided for @auth_login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get auth_login;

  /// No description provided for @auth_register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get auth_register;

  /// No description provided for @auth_continue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get auth_continue;

  /// No description provided for @auth_create_account.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get auth_create_account;

  /// No description provided for @auth_already_have_account.
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get auth_already_have_account;

  /// No description provided for @auth_no_account.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account?'**
  String get auth_no_account;

  /// No description provided for @auth_enter_phone.
  ///
  /// In en, this message translates to:
  /// **'Enter phone number'**
  String get auth_enter_phone;

  /// No description provided for @auth_enter_password.
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get auth_enter_password;

  /// No description provided for @auth_enter_full_name.
  ///
  /// In en, this message translates to:
  /// **'Enter full name'**
  String get auth_enter_full_name;

  /// No description provided for @auth_min_password.
  ///
  /// In en, this message translates to:
  /// **'Minimum 6 characters'**
  String get auth_min_password;

  /// No description provided for @auth_invalid_phone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get auth_invalid_phone;

  /// No description provided for @additional_data_title.
  ///
  /// In en, this message translates to:
  /// **'Additional Information'**
  String get additional_data_title;

  /// No description provided for @additional_data_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Fill in the details to continue'**
  String get additional_data_subtitle;

  /// No description provided for @field_age.
  ///
  /// In en, this message translates to:
  /// **'Age'**
  String get field_age;

  /// No description provided for @field_gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get field_gender;

  /// No description provided for @field_male.
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get field_male;

  /// No description provided for @field_female.
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get field_female;

  /// No description provided for @field_pregnant.
  ///
  /// In en, this message translates to:
  /// **'Are you pregnant?'**
  String get field_pregnant;

  /// No description provided for @field_yes.
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get field_yes;

  /// No description provided for @field_no.
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get field_no;

  /// No description provided for @field_children_count.
  ///
  /// In en, this message translates to:
  /// **'Number of children'**
  String get field_children_count;

  /// No description provided for @field_youngest_child_age.
  ///
  /// In en, this message translates to:
  /// **'Youngest child\'s age'**
  String get field_youngest_child_age;

  /// No description provided for @field_address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get field_address;

  /// No description provided for @home_title.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home_title;

  /// No description provided for @articles_title.
  ///
  /// In en, this message translates to:
  /// **'Articles'**
  String get articles_title;

  /// No description provided for @checklists_title.
  ///
  /// In en, this message translates to:
  /// **'Checklists'**
  String get checklists_title;

  /// No description provided for @categories_title.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get categories_title;

  /// No description provided for @popular_articles.
  ///
  /// In en, this message translates to:
  /// **'Popular Articles'**
  String get popular_articles;

  /// No description provided for @daily_tip.
  ///
  /// In en, this message translates to:
  /// **'Daily Tip'**
  String get daily_tip;

  /// No description provided for @subscription_title.
  ///
  /// In en, this message translates to:
  /// **'Subscription'**
  String get subscription_title;

  /// No description provided for @subscription_status.
  ///
  /// In en, this message translates to:
  /// **'Subscription status'**
  String get subscription_status;

  /// No description provided for @subscription_expiry.
  ///
  /// In en, this message translates to:
  /// **'Expiration date'**
  String get subscription_expiry;

  /// No description provided for @subscription_buy.
  ///
  /// In en, this message translates to:
  /// **'Buy Subscription'**
  String get subscription_buy;

  /// No description provided for @payment_history.
  ///
  /// In en, this message translates to:
  /// **'Payment History'**
  String get payment_history;

  /// No description provided for @logout.
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// No description provided for @error_connection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get error_connection;

  /// No description provided for @error_server.
  ///
  /// In en, this message translates to:
  /// **'Server error'**
  String get error_server;

  /// No description provided for @error_unknown.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get error_unknown;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// No description provided for @userSub.
  ///
  /// In en, this message translates to:
  /// **'Full name, phone, email'**
  String get userSub;

  /// No description provided for @subscriptionSub.
  ///
  /// In en, this message translates to:
  /// **'Status / expiration date'**
  String get subscriptionSub;

  /// No description provided for @paymentsSub.
  ///
  /// In en, this message translates to:
  /// **'List of payments'**
  String get paymentsSub;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en', 'ru', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
    case 'ru': return AppLocalizationsRu();
    case 'tr': return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
