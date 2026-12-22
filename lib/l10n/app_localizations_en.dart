// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get app_name => 'Balam care';

  @override
  String get auth_login => 'Login';

  @override
  String get auth_register => 'Register';

  @override
  String get auth_continue => 'Continue';

  @override
  String get auth_create_account => 'Create Account';

  @override
  String get auth_already_have_account => 'Already have an account?';

  @override
  String get auth_no_account => 'Don\'t have an account?';

  @override
  String get auth_enter_phone => 'Enter phone number';

  @override
  String get auth_enter_password => 'Enter password';

  @override
  String get auth_enter_full_name => 'Enter full name';

  @override
  String get auth_min_password => 'Minimum 6 characters';

  @override
  String get auth_create_password => 'Create a password';

  @override
  String get auth_password_six_digits => 'Password must consist of at least 6 characters';

  @override
  String get auth_invalid_phone => 'Enter a valid phone number';

  @override
  String get auth_register_subtitle => 'Create an account to continue';

  @override
  String get field_age => 'Date of birth';

  @override
  String get field_birthday_hint => 'Select date of birth';

  @override
  String get field_gender => 'Gender';

  @override
  String get field_male => 'Male';

  @override
  String get field_female => 'Female';

  @override
  String get field_pregnant => 'Are you pregnant?';

  @override
  String get field_yes => 'Yes';

  @override
  String get field_no => 'No';

  @override
  String get field_children_count => 'Number of children';

  @override
  String get children_count_none => 'No children';

  @override
  String get children_count_5_plus => '5+';

  @override
  String get field_youngest_child_age => 'Youngest child\'s age';

  @override
  String get field_address => 'Address';

  @override
  String get home_title => 'Home';

  @override
  String get articles_title => 'Articles';

  @override
  String get checklists_title => 'Checklists';

  @override
  String get categories_title => 'Categories';

  @override
  String get popular_articles => 'Popular Articles';

  @override
  String get daily_tip => 'Daily Tip';

  @override
  String get subscription_title => 'Subscription';

  @override
  String get subscription_status => 'Subscription status';

  @override
  String get subscription_expiry => 'Expiration date';

  @override
  String get subscription_buy => 'Buy Subscription';

  @override
  String get subscription_extend => 'Extend subscription';

  @override
  String get payment_history => 'Payment History';

  @override
  String get logout => 'Logout';

  @override
  String get error_connection => 'No internet connection';

  @override
  String get error_server => 'Server error';

  @override
  String get error_unknown => 'Something went wrong';

  @override
  String get error_message => 'An error occurred';

  @override
  String get profile => 'Profile';

  @override
  String get user => 'User';

  @override
  String get userSub => 'Full name, phone, email';

  @override
  String get subscriptionSub => 'Status / expiration date';

  @override
  String get paymentsSub => 'List of payments';

  @override
  String get auth_login_subtitle => 'Sign in to continue';

  @override
  String get field_phone => 'Phone';

  @override
  String get auth_enter_full_phone => 'Enter full number';

  @override
  String get auth_invalid_country_code => 'Invalid country code';

  @override
  String get field_full_name => 'Full name';

  @override
  String get field_password => 'Password';

  @override
  String get field_age_empty_message => 'Enter age';

  @override
  String get validation_enter_number => 'Enter a number';

  @override
  String validation_min_value(Object min) {
    return 'Minimum $min';
  }

  @override
  String validation_max_value(Object max) {
    return 'Maximum $max';
  }

  @override
  String get validation_name_too_short => 'Name too short';

  @override
  String get validation_phone_required => 'Enter phone number';

  @override
  String get validation_phone_full => 'Enter full number';

  @override
  String get language_choose => 'Choose your language';

  @override
  String get language_turkmen => 'Turkmen';

  @override
  String get language_turkmen_subtitle => 'Turkmen language';

  @override
  String get language_russian => 'Russian';

  @override
  String get language_russian_subtitle => 'Russian language';

  @override
  String get language_change_later => 'You can change language later in settings';

  @override
  String get splash_welcome_message => 'Welcome to the Balam care online platform';

  @override
  String get splash_disclaimer => 'This platform is for pregnant women and mothers with children up to 3 years. Advice is for information only. Consult a doctor.';

  @override
  String get agreement => 'Agree to the terms';

  @override
  String get paywall_message => 'To see other contents you need to pay for a subscription.';

  @override
  String get paywall_title_subscription_expired => 'Your subscription is expired';

  @override
  String get paywall_button_subscribe => 'Subscribe';

  @override
  String get new_articles => 'New articles';

  @override
  String get free_sections => 'Free sections';

  @override
  String get read_article => 'Read';

  @override
  String get error_generic => 'Error';

  @override
  String get error_load_categories => 'Failed to load categories';

  @override
  String get error_load_new_articles => 'Failed to load new articles';

  @override
  String get articles_category_title => 'Articles';

  @override
  String get articles_empty => 'No articles yet';

  @override
  String get articles_view_list => 'List';

  @override
  String get articles_view_categories => 'Categories';

  @override
  String get no_data => 'No data';

  @override
  String get article_listen_audio_hint => 'Listen to article audio (headphones)';

  @override
  String get play => 'Play';

  @override
  String get read_more => 'Read more';

  @override
  String get stat_read => 'Read';

  @override
  String get stat_views => 'Views';

  @override
  String get stat_likes => 'Likes';

  @override
  String get search_title => 'Search';

  @override
  String search_title_with_query(Object query) {
    return 'Search: $query';
  }

  @override
  String get search_no_results => 'No results found';

  @override
  String get search_hint => 'Search...';

  @override
  String get search_subscribe_hint => 'Subscribe to search across all articles';

  @override
  String get section_fallback_title => 'Section';

  @override
  String get article_fallback_title => 'Article';

  @override
  String get media_title => 'Media';

  @override
  String get media_video_section => 'Video section';

  @override
  String get media_audio_section => 'Audio section';

  @override
  String get media_no_video_categories => 'No video categories';

  @override
  String get media_no_audio_categories => 'No audio categories';

  @override
  String get media_no_media_files => 'No media files';

  @override
  String get media_video => 'Video';

  @override
  String get media_audio => 'Audio';

  @override
  String get retry => 'Retry';

  @override
  String get error_load_media => 'Failed to load media';

  @override
  String get error_media_not_found => 'Media not found';

  @override
  String get error_no_stream_url => 'No stream URL';

  @override
  String get error_load_video => 'Failed to load video';

  @override
  String get error_load_audio => 'Failed to load audio';

  @override
  String get error_load_media_files => 'Failed to load media files';

  @override
  String get error_load_video_categories => 'Failed to load video categories';

  @override
  String get error_load_audio_categories => 'Failed to load audio categories';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get edit => 'Edit';

  @override
  String get profile_updated => 'Profile updated';

  @override
  String get locale_ru => 'RU';

  @override
  String get locale_tm => 'TM';

  @override
  String get profile_language => 'Language';

  @override
  String get error_open_dialer => 'Could not open phone dialer';

  @override
  String get error_load_profile => 'Failed to load profile';

  @override
  String get subscription_renew => 'Renew subscription';

  @override
  String get subscription_active => 'Active';

  @override
  String get subscription_plan => 'Plan';

  @override
  String get subscription_plan_price => '20 TMT / month';

  @override
  String get subscription_activation_method => 'Activation method';

  @override
  String get subscription_activation_online => 'Online payment';

  @override
  String get subscription_inactive => 'Inactive';

  @override
  String get payment_method_title => 'Payment method';

  @override
  String get payment_method_subtitle => 'Choose how you want to pay for your subscription.';

  @override
  String get payment_method_card_title => 'Bank card';

  @override
  String get payment_bank_select_title => 'Select bank';

  @override
  String get payment_bank_rysgal => 'Rysgal bank';

  @override
  String get payment_bank_senagat => 'Senagat bank';

  @override
  String get payment_bank_halk => 'Halk bank we beýlekiler';

  @override
  String get payment_status_subscription_activated => 'Subscription activated/renewed';

  @override
  String get payment_status_processing => 'Payment is being processed';

  @override
  String get payment_status_failed => 'Payment failed';

  @override
  String payment_status_polling_attempt(int current, int total) {
    return 'Checking payment ($current/$total)';
  }

  @override
  String get payment_method_card_subtitle => 'Pay online on a secure page inside the app.';

  @override
  String get payment_method_transfer_title => 'Bank transfer';

  @override
  String get payment_method_transfer_subtitle => 'Pay by transfer and confirm with the administrator.';

  @override
  String get payment_method_promo_title => 'Promo code';

  @override
  String get payment_method_promo_dialog_title => 'Redeem promo code';

  @override
  String get payment_method_promo_code_hint => 'Enter promo code';

  @override
  String get payment_method_promo_submit => 'Redeem';

  @override
  String get payment_method_promo_cancel => 'Cancel';

  @override
  String get payment_method_promo_validation_required => 'Please enter a promo code';

  @override
  String get payment_transfer_page_title => 'Payment by transfer';

  @override
  String get payment_transfer_intro => 'Use this option if you pay by bank transfer. After the transfer, call the administrator so your subscription can be activated.';

  @override
  String get payment_transfer_admin_phone_label => 'Administrator phone';

  @override
  String get payment_transfer_step_1 => 'Transfer the subscription amount using your bank\'s app or branch.';

  @override
  String get payment_transfer_step_2 => 'Call the administrator and say you paid by transfer.';

  @override
  String get payment_transfer_step_3 => 'Mention the phone number you use in this app so we can find your account.';

  @override
  String get payment_transfer_call_button => 'Call administrator';

  @override
  String get payment_transfer_copy_number => 'Copy number';

  @override
  String get payment_transfer_number_copied => 'Number copied';

  @override
  String get payment_transfer_tariffs_title => 'Tariffs';

  @override
  String payment_transfer_tariff_1_month(int price) {
    return '1 month — $price TMT';
  }

  @override
  String payment_transfer_tariff_3_months(int price) {
    return '3 months — $price TMT';
  }

  @override
  String payment_transfer_tariff_6_months(int price) {
    return '6 months — $price TMT';
  }

  @override
  String get payment_webview_title => 'Card payment';

  @override
  String get error_load_checkout_url => 'Could not start card payment. Please try again.';

  @override
  String get payment_status_success => 'Success';

  @override
  String get user_page_title => 'User';

  @override
  String get user_full_name => 'Full name';

  @override
  String get user_phone => 'Phone';

  @override
  String get user_email => 'Email';

  @override
  String get user_address => 'Address';

  @override
  String get user_children => 'Children';

  @override
  String get user_youngest_age => 'Youngest child age';

  @override
  String get user_gender => 'Gender';

  @override
  String get user_pregnant => 'Pregnant';

  @override
  String get user_dash => '—';

  @override
  String get checklists_placeholder => 'Checklists: coming soon';

  @override
  String get error_validation => 'Validation error';

  @override
  String get error_auth => 'Auth error';

  @override
  String get error_forbidden => 'Forbidden';

  @override
  String get error_not_found => 'Not found';

  @override
  String get error_empty_response => 'Empty response';

  @override
  String get confirm_logout => 'Are you sure you want to logout?';

  @override
  String get not_loaded => 'Failed to load';

  @override
  String get new_videos => 'New videos';

  @override
  String get fill_information => 'Fill in information';

  @override
  String get auth_fill_info_subtitle => 'Tell us about yourself to continue';

  @override
  String get auth_send_code => 'Send code';

  @override
  String get auth_otp_phone_subtitle => 'Enter your phone number to sign in';

  @override
  String get auth_otp_title => 'Verification code';

  @override
  String get auth_otp_subtitle => 'Enter the 4-digit code sent to your phone';

  @override
  String get auth_otp_hint => 'Code';

  @override
  String get auth_otp_verify => 'Verify';

  @override
  String get auth_otp_resend => 'Resend code';

  @override
  String get auth_otp_delivery_manual => 'SMS was not sent. Ask an administrator for the code.';

  @override
  String get force_update_title => 'Update required';

  @override
  String get force_update_body => 'Please update the app to continue.';

  @override
  String get force_update_button => 'Update';

  @override
  String get soft_update_title => 'Update available';

  @override
  String get soft_update_body => 'A newer version is available. Update to get the latest features.';

  @override
  String get soft_update_later => 'Later';

  @override
  String get soft_update_now => 'Update';

  @override
  String get subscribers_only_title => 'Subscribers only';

  @override
  String get subscribers_only_message => 'This content is available to accounts with an active subscription.';

  @override
  String get subscribers_only_close => 'OK';
}
