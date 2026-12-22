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
  /// **'Balam care'**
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

  /// No description provided for @auth_create_password.
  ///
  /// In en, this message translates to:
  /// **'Create a password'**
  String get auth_create_password;

  /// No description provided for @auth_password_six_digits.
  ///
  /// In en, this message translates to:
  /// **'Password must consist of at least 6 characters'**
  String get auth_password_six_digits;

  /// No description provided for @auth_invalid_phone.
  ///
  /// In en, this message translates to:
  /// **'Enter a valid phone number'**
  String get auth_invalid_phone;

  /// No description provided for @auth_register_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Create an account to continue'**
  String get auth_register_subtitle;

  /// No description provided for @field_age.
  ///
  /// In en, this message translates to:
  /// **'Date of birth'**
  String get field_age;

  /// No description provided for @field_birthday_hint.
  ///
  /// In en, this message translates to:
  /// **'Select date of birth'**
  String get field_birthday_hint;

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

  /// No description provided for @children_count_none.
  ///
  /// In en, this message translates to:
  /// **'No children'**
  String get children_count_none;

  /// No description provided for @children_count_5_plus.
  ///
  /// In en, this message translates to:
  /// **'5+'**
  String get children_count_5_plus;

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

  /// No description provided for @subscription_extend.
  ///
  /// In en, this message translates to:
  /// **'Extend subscription'**
  String get subscription_extend;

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

  /// No description provided for @error_message.
  ///
  /// In en, this message translates to:
  /// **'An error occurred'**
  String get error_message;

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

  /// No description provided for @auth_login_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Sign in to continue'**
  String get auth_login_subtitle;

  /// No description provided for @field_phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get field_phone;

  /// No description provided for @auth_enter_full_phone.
  ///
  /// In en, this message translates to:
  /// **'Enter full number'**
  String get auth_enter_full_phone;

  /// No description provided for @auth_invalid_country_code.
  ///
  /// In en, this message translates to:
  /// **'Invalid country code'**
  String get auth_invalid_country_code;

  /// No description provided for @field_full_name.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get field_full_name;

  /// No description provided for @field_password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get field_password;

  /// No description provided for @field_age_empty_message.
  ///
  /// In en, this message translates to:
  /// **'Enter age'**
  String get field_age_empty_message;

  /// No description provided for @validation_enter_number.
  ///
  /// In en, this message translates to:
  /// **'Enter a number'**
  String get validation_enter_number;

  /// No description provided for @validation_min_value.
  ///
  /// In en, this message translates to:
  /// **'Minimum {min}'**
  String validation_min_value(Object min);

  /// No description provided for @validation_max_value.
  ///
  /// In en, this message translates to:
  /// **'Maximum {max}'**
  String validation_max_value(Object max);

  /// No description provided for @validation_name_too_short.
  ///
  /// In en, this message translates to:
  /// **'Name too short'**
  String get validation_name_too_short;

  /// No description provided for @validation_phone_required.
  ///
  /// In en, this message translates to:
  /// **'Enter phone number'**
  String get validation_phone_required;

  /// No description provided for @validation_phone_full.
  ///
  /// In en, this message translates to:
  /// **'Enter full number'**
  String get validation_phone_full;

  /// No description provided for @language_choose.
  ///
  /// In en, this message translates to:
  /// **'Choose your language'**
  String get language_choose;

  /// No description provided for @language_turkmen.
  ///
  /// In en, this message translates to:
  /// **'Turkmen'**
  String get language_turkmen;

  /// No description provided for @language_turkmen_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Turkmen language'**
  String get language_turkmen_subtitle;

  /// No description provided for @language_russian.
  ///
  /// In en, this message translates to:
  /// **'Russian'**
  String get language_russian;

  /// No description provided for @language_russian_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Russian language'**
  String get language_russian_subtitle;

  /// No description provided for @language_change_later.
  ///
  /// In en, this message translates to:
  /// **'You can change language later in settings'**
  String get language_change_later;

  /// No description provided for @splash_welcome_message.
  ///
  /// In en, this message translates to:
  /// **'Welcome to the Balam care online platform'**
  String get splash_welcome_message;

  /// No description provided for @splash_disclaimer.
  ///
  /// In en, this message translates to:
  /// **'This platform is for pregnant women and mothers with children up to 3 years. Advice is for information only. Consult a doctor.'**
  String get splash_disclaimer;

  /// No description provided for @agreement.
  ///
  /// In en, this message translates to:
  /// **'Agree to the terms'**
  String get agreement;

  /// No description provided for @paywall_message.
  ///
  /// In en, this message translates to:
  /// **'To see other contents you need to pay for a subscription.'**
  String get paywall_message;

  /// No description provided for @paywall_title_subscription_expired.
  ///
  /// In en, this message translates to:
  /// **'Your subscription is expired'**
  String get paywall_title_subscription_expired;

  /// No description provided for @paywall_button_subscribe.
  ///
  /// In en, this message translates to:
  /// **'Subscribe'**
  String get paywall_button_subscribe;

  /// No description provided for @new_articles.
  ///
  /// In en, this message translates to:
  /// **'New articles'**
  String get new_articles;

  /// No description provided for @free_sections.
  ///
  /// In en, this message translates to:
  /// **'Free sections'**
  String get free_sections;

  /// No description provided for @read_article.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get read_article;

  /// No description provided for @error_generic.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error_generic;

  /// No description provided for @error_load_categories.
  ///
  /// In en, this message translates to:
  /// **'Failed to load categories'**
  String get error_load_categories;

  /// No description provided for @error_load_new_articles.
  ///
  /// In en, this message translates to:
  /// **'Failed to load new articles'**
  String get error_load_new_articles;

  /// No description provided for @articles_category_title.
  ///
  /// In en, this message translates to:
  /// **'Articles'**
  String get articles_category_title;

  /// No description provided for @articles_empty.
  ///
  /// In en, this message translates to:
  /// **'No articles yet'**
  String get articles_empty;

  /// No description provided for @articles_view_list.
  ///
  /// In en, this message translates to:
  /// **'List'**
  String get articles_view_list;

  /// No description provided for @articles_view_categories.
  ///
  /// In en, this message translates to:
  /// **'Categories'**
  String get articles_view_categories;

  /// No description provided for @no_data.
  ///
  /// In en, this message translates to:
  /// **'No data'**
  String get no_data;

  /// No description provided for @article_listen_audio_hint.
  ///
  /// In en, this message translates to:
  /// **'Listen to article audio (headphones)'**
  String get article_listen_audio_hint;

  /// No description provided for @play.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get play;

  /// No description provided for @read_more.
  ///
  /// In en, this message translates to:
  /// **'Read more'**
  String get read_more;

  /// No description provided for @stat_read.
  ///
  /// In en, this message translates to:
  /// **'Read'**
  String get stat_read;

  /// No description provided for @stat_views.
  ///
  /// In en, this message translates to:
  /// **'Views'**
  String get stat_views;

  /// No description provided for @stat_likes.
  ///
  /// In en, this message translates to:
  /// **'Likes'**
  String get stat_likes;

  /// No description provided for @search_title.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get search_title;

  /// No description provided for @search_title_with_query.
  ///
  /// In en, this message translates to:
  /// **'Search: {query}'**
  String search_title_with_query(Object query);

  /// No description provided for @search_no_results.
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get search_no_results;

  /// No description provided for @search_hint.
  ///
  /// In en, this message translates to:
  /// **'Search...'**
  String get search_hint;

  /// No description provided for @search_subscribe_hint.
  ///
  /// In en, this message translates to:
  /// **'Subscribe to search across all articles'**
  String get search_subscribe_hint;

  /// No description provided for @section_fallback_title.
  ///
  /// In en, this message translates to:
  /// **'Section'**
  String get section_fallback_title;

  /// No description provided for @article_fallback_title.
  ///
  /// In en, this message translates to:
  /// **'Article'**
  String get article_fallback_title;

  /// No description provided for @media_title.
  ///
  /// In en, this message translates to:
  /// **'Media'**
  String get media_title;

  /// No description provided for @media_video_section.
  ///
  /// In en, this message translates to:
  /// **'Video section'**
  String get media_video_section;

  /// No description provided for @media_audio_section.
  ///
  /// In en, this message translates to:
  /// **'Audio section'**
  String get media_audio_section;

  /// No description provided for @media_no_video_categories.
  ///
  /// In en, this message translates to:
  /// **'No video categories'**
  String get media_no_video_categories;

  /// No description provided for @media_no_audio_categories.
  ///
  /// In en, this message translates to:
  /// **'No audio categories'**
  String get media_no_audio_categories;

  /// No description provided for @media_no_media_files.
  ///
  /// In en, this message translates to:
  /// **'No media files'**
  String get media_no_media_files;

  /// No description provided for @media_video.
  ///
  /// In en, this message translates to:
  /// **'Video'**
  String get media_video;

  /// No description provided for @media_audio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get media_audio;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @error_load_media.
  ///
  /// In en, this message translates to:
  /// **'Failed to load media'**
  String get error_load_media;

  /// No description provided for @error_media_not_found.
  ///
  /// In en, this message translates to:
  /// **'Media not found'**
  String get error_media_not_found;

  /// No description provided for @error_no_stream_url.
  ///
  /// In en, this message translates to:
  /// **'No stream URL'**
  String get error_no_stream_url;

  /// No description provided for @error_load_video.
  ///
  /// In en, this message translates to:
  /// **'Failed to load video'**
  String get error_load_video;

  /// No description provided for @error_load_audio.
  ///
  /// In en, this message translates to:
  /// **'Failed to load audio'**
  String get error_load_audio;

  /// No description provided for @error_load_media_files.
  ///
  /// In en, this message translates to:
  /// **'Failed to load media files'**
  String get error_load_media_files;

  /// No description provided for @error_load_video_categories.
  ///
  /// In en, this message translates to:
  /// **'Failed to load video categories'**
  String get error_load_video_categories;

  /// No description provided for @error_load_audio_categories.
  ///
  /// In en, this message translates to:
  /// **'Failed to load audio categories'**
  String get error_load_audio_categories;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @profile_updated.
  ///
  /// In en, this message translates to:
  /// **'Profile updated'**
  String get profile_updated;

  /// No description provided for @locale_ru.
  ///
  /// In en, this message translates to:
  /// **'RU'**
  String get locale_ru;

  /// No description provided for @locale_tm.
  ///
  /// In en, this message translates to:
  /// **'TM'**
  String get locale_tm;

  /// No description provided for @profile_language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get profile_language;

  /// No description provided for @error_open_dialer.
  ///
  /// In en, this message translates to:
  /// **'Could not open phone dialer'**
  String get error_open_dialer;

  /// No description provided for @error_load_profile.
  ///
  /// In en, this message translates to:
  /// **'Failed to load profile'**
  String get error_load_profile;

  /// No description provided for @subscription_renew.
  ///
  /// In en, this message translates to:
  /// **'Renew subscription'**
  String get subscription_renew;

  /// No description provided for @subscription_active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get subscription_active;

  /// No description provided for @subscription_plan.
  ///
  /// In en, this message translates to:
  /// **'Plan'**
  String get subscription_plan;

  /// No description provided for @subscription_plan_price.
  ///
  /// In en, this message translates to:
  /// **'20 TMT / month'**
  String get subscription_plan_price;

  /// No description provided for @subscription_activation_method.
  ///
  /// In en, this message translates to:
  /// **'Activation method'**
  String get subscription_activation_method;

  /// No description provided for @subscription_activation_online.
  ///
  /// In en, this message translates to:
  /// **'Online payment'**
  String get subscription_activation_online;

  /// No description provided for @subscription_inactive.
  ///
  /// In en, this message translates to:
  /// **'Inactive'**
  String get subscription_inactive;

  /// No description provided for @payment_method_title.
  ///
  /// In en, this message translates to:
  /// **'Payment method'**
  String get payment_method_title;

  /// No description provided for @payment_method_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Choose how you want to pay for your subscription.'**
  String get payment_method_subtitle;

  /// No description provided for @payment_method_card_title.
  ///
  /// In en, this message translates to:
  /// **'Bank card'**
  String get payment_method_card_title;

  /// No description provided for @payment_bank_select_title.
  ///
  /// In en, this message translates to:
  /// **'Select bank'**
  String get payment_bank_select_title;

  /// No description provided for @payment_bank_rysgal.
  ///
  /// In en, this message translates to:
  /// **'Rysgal bank'**
  String get payment_bank_rysgal;

  /// No description provided for @payment_bank_senagat.
  ///
  /// In en, this message translates to:
  /// **'Senagat bank'**
  String get payment_bank_senagat;

  /// No description provided for @payment_bank_halk.
  ///
  /// In en, this message translates to:
  /// **'Halk bank we beýlekiler'**
  String get payment_bank_halk;

  /// No description provided for @payment_status_subscription_activated.
  ///
  /// In en, this message translates to:
  /// **'Subscription activated/renewed'**
  String get payment_status_subscription_activated;

  /// No description provided for @payment_status_processing.
  ///
  /// In en, this message translates to:
  /// **'Payment is being processed'**
  String get payment_status_processing;

  /// No description provided for @payment_status_failed.
  ///
  /// In en, this message translates to:
  /// **'Payment failed'**
  String get payment_status_failed;

  /// No description provided for @payment_status_polling_attempt.
  ///
  /// In en, this message translates to:
  /// **'Checking payment ({current}/{total})'**
  String payment_status_polling_attempt(int current, int total);

  /// No description provided for @payment_method_card_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Pay online on a secure page inside the app.'**
  String get payment_method_card_subtitle;

  /// No description provided for @payment_method_transfer_title.
  ///
  /// In en, this message translates to:
  /// **'Bank transfer'**
  String get payment_method_transfer_title;

  /// No description provided for @payment_method_transfer_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Pay by transfer and confirm with the administrator.'**
  String get payment_method_transfer_subtitle;

  /// No description provided for @payment_method_promo_title.
  ///
  /// In en, this message translates to:
  /// **'Promo code'**
  String get payment_method_promo_title;

  /// No description provided for @payment_method_promo_dialog_title.
  ///
  /// In en, this message translates to:
  /// **'Redeem promo code'**
  String get payment_method_promo_dialog_title;

  /// No description provided for @payment_method_promo_code_hint.
  ///
  /// In en, this message translates to:
  /// **'Enter promo code'**
  String get payment_method_promo_code_hint;

  /// No description provided for @payment_method_promo_submit.
  ///
  /// In en, this message translates to:
  /// **'Redeem'**
  String get payment_method_promo_submit;

  /// No description provided for @payment_method_promo_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get payment_method_promo_cancel;

  /// No description provided for @payment_method_promo_validation_required.
  ///
  /// In en, this message translates to:
  /// **'Please enter a promo code'**
  String get payment_method_promo_validation_required;

  /// No description provided for @payment_transfer_page_title.
  ///
  /// In en, this message translates to:
  /// **'Payment by transfer'**
  String get payment_transfer_page_title;

  /// No description provided for @payment_transfer_intro.
  ///
  /// In en, this message translates to:
  /// **'Use this option if you pay by bank transfer. After the transfer, call the administrator so your subscription can be activated.'**
  String get payment_transfer_intro;

  /// No description provided for @payment_transfer_admin_phone_label.
  ///
  /// In en, this message translates to:
  /// **'Administrator phone'**
  String get payment_transfer_admin_phone_label;

  /// No description provided for @payment_transfer_step_1.
  ///
  /// In en, this message translates to:
  /// **'Transfer the subscription amount using your bank\'s app or branch.'**
  String get payment_transfer_step_1;

  /// No description provided for @payment_transfer_step_2.
  ///
  /// In en, this message translates to:
  /// **'Call the administrator and say you paid by transfer.'**
  String get payment_transfer_step_2;

  /// No description provided for @payment_transfer_step_3.
  ///
  /// In en, this message translates to:
  /// **'Mention the phone number you use in this app so we can find your account.'**
  String get payment_transfer_step_3;

  /// No description provided for @payment_transfer_call_button.
  ///
  /// In en, this message translates to:
  /// **'Call administrator'**
  String get payment_transfer_call_button;

  /// No description provided for @payment_transfer_copy_number.
  ///
  /// In en, this message translates to:
  /// **'Copy number'**
  String get payment_transfer_copy_number;

  /// No description provided for @payment_transfer_number_copied.
  ///
  /// In en, this message translates to:
  /// **'Number copied'**
  String get payment_transfer_number_copied;

  /// No description provided for @payment_transfer_tariffs_title.
  ///
  /// In en, this message translates to:
  /// **'Tariffs'**
  String get payment_transfer_tariffs_title;

  /// No description provided for @payment_transfer_tariff_1_month.
  ///
  /// In en, this message translates to:
  /// **'1 month — {price} TMT'**
  String payment_transfer_tariff_1_month(int price);

  /// No description provided for @payment_transfer_tariff_3_months.
  ///
  /// In en, this message translates to:
  /// **'3 months — {price} TMT'**
  String payment_transfer_tariff_3_months(int price);

  /// No description provided for @payment_transfer_tariff_6_months.
  ///
  /// In en, this message translates to:
  /// **'6 months — {price} TMT'**
  String payment_transfer_tariff_6_months(int price);

  /// No description provided for @payment_webview_title.
  ///
  /// In en, this message translates to:
  /// **'Card payment'**
  String get payment_webview_title;

  /// No description provided for @error_load_checkout_url.
  ///
  /// In en, this message translates to:
  /// **'Could not start card payment. Please try again.'**
  String get error_load_checkout_url;

  /// No description provided for @payment_status_success.
  ///
  /// In en, this message translates to:
  /// **'Success'**
  String get payment_status_success;

  /// No description provided for @user_page_title.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user_page_title;

  /// No description provided for @user_full_name.
  ///
  /// In en, this message translates to:
  /// **'Full name'**
  String get user_full_name;

  /// No description provided for @user_phone.
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get user_phone;

  /// No description provided for @user_email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get user_email;

  /// No description provided for @user_address.
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get user_address;

  /// No description provided for @user_children.
  ///
  /// In en, this message translates to:
  /// **'Children'**
  String get user_children;

  /// No description provided for @user_youngest_age.
  ///
  /// In en, this message translates to:
  /// **'Youngest child age'**
  String get user_youngest_age;

  /// No description provided for @user_gender.
  ///
  /// In en, this message translates to:
  /// **'Gender'**
  String get user_gender;

  /// No description provided for @user_pregnant.
  ///
  /// In en, this message translates to:
  /// **'Pregnant'**
  String get user_pregnant;

  /// No description provided for @user_dash.
  ///
  /// In en, this message translates to:
  /// **'—'**
  String get user_dash;

  /// No description provided for @checklists_placeholder.
  ///
  /// In en, this message translates to:
  /// **'Checklists: coming soon'**
  String get checklists_placeholder;

  /// No description provided for @error_validation.
  ///
  /// In en, this message translates to:
  /// **'Validation error'**
  String get error_validation;

  /// No description provided for @error_auth.
  ///
  /// In en, this message translates to:
  /// **'Auth error'**
  String get error_auth;

  /// No description provided for @error_forbidden.
  ///
  /// In en, this message translates to:
  /// **'Forbidden'**
  String get error_forbidden;

  /// No description provided for @error_not_found.
  ///
  /// In en, this message translates to:
  /// **'Not found'**
  String get error_not_found;

  /// No description provided for @error_empty_response.
  ///
  /// In en, this message translates to:
  /// **'Empty response'**
  String get error_empty_response;

  /// No description provided for @confirm_logout.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to logout?'**
  String get confirm_logout;

  /// No description provided for @not_loaded.
  ///
  /// In en, this message translates to:
  /// **'Failed to load'**
  String get not_loaded;

  /// No description provided for @new_videos.
  ///
  /// In en, this message translates to:
  /// **'New videos'**
  String get new_videos;

  /// No description provided for @fill_information.
  ///
  /// In en, this message translates to:
  /// **'Fill in information'**
  String get fill_information;

  /// No description provided for @auth_fill_info_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Tell us about yourself to continue'**
  String get auth_fill_info_subtitle;

  /// No description provided for @auth_send_code.
  ///
  /// In en, this message translates to:
  /// **'Send code'**
  String get auth_send_code;

  /// No description provided for @auth_otp_phone_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter your phone number to sign in'**
  String get auth_otp_phone_subtitle;

  /// No description provided for @auth_otp_title.
  ///
  /// In en, this message translates to:
  /// **'Verification code'**
  String get auth_otp_title;

  /// No description provided for @auth_otp_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Enter the 4-digit code sent to your phone'**
  String get auth_otp_subtitle;

  /// No description provided for @auth_otp_hint.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get auth_otp_hint;

  /// No description provided for @auth_otp_verify.
  ///
  /// In en, this message translates to:
  /// **'Verify'**
  String get auth_otp_verify;

  /// No description provided for @auth_otp_resend.
  ///
  /// In en, this message translates to:
  /// **'Resend code'**
  String get auth_otp_resend;

  /// No description provided for @auth_otp_delivery_manual.
  ///
  /// In en, this message translates to:
  /// **'SMS was not sent. Ask an administrator for the code.'**
  String get auth_otp_delivery_manual;

  /// No description provided for @force_update_title.
  ///
  /// In en, this message translates to:
  /// **'Update required'**
  String get force_update_title;

  /// No description provided for @force_update_body.
  ///
  /// In en, this message translates to:
  /// **'Please update the app to continue.'**
  String get force_update_body;

  /// No description provided for @force_update_button.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get force_update_button;

  /// No description provided for @soft_update_title.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get soft_update_title;

  /// No description provided for @soft_update_body.
  ///
  /// In en, this message translates to:
  /// **'A newer version is available. Update to get the latest features.'**
  String get soft_update_body;

  /// No description provided for @soft_update_later.
  ///
  /// In en, this message translates to:
  /// **'Later'**
  String get soft_update_later;

  /// No description provided for @soft_update_now.
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get soft_update_now;

  /// iOS sheet title for a signed-in user without a subscription. Must not mention buying or prices (App Store 3.1.3a).
  ///
  /// In en, this message translates to:
  /// **'Subscribers only'**
  String get subscribers_only_title;

  /// iOS sheet body for locked content. Must not mention prices, payment or where to buy.
  ///
  /// In en, this message translates to:
  /// **'This content is available to accounts with an active subscription.'**
  String get subscribers_only_message;

  /// Button that closes the subscribers-only sheet.
  ///
  /// In en, this message translates to:
  /// **'OK'**
  String get subscribers_only_close;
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
