// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get app_name => 'Bäbejigmiň idegi';

  @override
  String get auth_login => 'Войти';

  @override
  String get auth_register => 'Регистрация';

  @override
  String get auth_continue => 'Продолжить';

  @override
  String get auth_create_account => 'Создать аккаунт';

  @override
  String get auth_already_have_account => 'У вас уже есть аккаунт?';

  @override
  String get auth_no_account => 'Нет аккаунта?';

  @override
  String get auth_enter_phone => 'Введите номер телефона';

  @override
  String get auth_enter_password => 'Введите пароль';

  @override
  String get auth_enter_full_name => 'Введите имя и фамилию';

  @override
  String get auth_min_password => 'Минимум 6 символов';

  @override
  String get auth_invalid_phone => 'Введите корректный номер';

  @override
  String get additional_data_title => 'Дополнительные данные';

  @override
  String get additional_data_subtitle => 'Заполните данные, чтобы продолжить';

  @override
  String get field_age => 'Возраст';

  @override
  String get field_gender => 'Пол';

  @override
  String get field_male => 'Мужской';

  @override
  String get field_female => 'Женский';

  @override
  String get field_pregnant => 'Вы беременны?';

  @override
  String get field_yes => 'Да';

  @override
  String get field_no => 'Нет';

  @override
  String get field_children_count => 'Сколько детей';

  @override
  String get field_youngest_child_age => 'Возраст младшего';

  @override
  String get field_address => 'Адрес';

  @override
  String get home_title => 'Главная';

  @override
  String get articles_title => 'Статьи';

  @override
  String get checklists_title => 'Чек-листы';

  @override
  String get categories_title => 'Категории';

  @override
  String get popular_articles => 'Популярные статьи';

  @override
  String get daily_tip => 'Совет дня';

  @override
  String get subscription_title => 'Подписка';

  @override
  String get subscription_status => 'Статус подписки';

  @override
  String get subscription_expiry => 'Дата окончания';

  @override
  String get subscription_buy => 'Оформить подписку';

  @override
  String get payment_history => 'История оплат';

  @override
  String get logout => 'Выйти';

  @override
  String get error_connection => 'Нет подключения к интернету';

  @override
  String get error_server => 'Ошибка сервера';

  @override
  String get error_unknown => 'Произошла ошибка';

  @override
  String get profile => 'Профиль';

  @override
  String get user => 'Пользователь';

  @override
  String get userSub => 'ФИО, телефон, email';

  @override
  String get subscriptionSub => 'Статус / дата окончания';

  @override
  String get paymentsSub => 'Список оплат';
}
