import 'package:baby_care/core/connectivity/connectivity_cubit.dart';
import 'package:baby_care/core/constants/strings/endpoints.dart';
import 'package:baby_care/core/network/dio_client.dart';
import 'package:baby_care/core/states/language_cubit.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:baby_care/core/storage/app_prefs.dart';
import 'package:baby_care/core/storage/secure_storage.dart';
import 'package:baby_care/features/articles/data/articles_api.dart';
import 'package:baby_care/features/articles/data/articles_repository.dart';
import 'package:baby_care/features/articles/presentation/state/article_detail/article_details_cubit.dart';
import 'package:baby_care/features/articles/presentation/state/article_subcategory/article_sub_category_cubit.dart';
import 'package:baby_care/features/articles/presentation/state/articles/articles_cubit.dart';
import 'package:baby_care/features/app_version/data/app_version_api.dart';
import 'package:baby_care/features/app_version/data/app_version_repository.dart';
import 'package:baby_care/features/auth/data/auth_datasource.dart';
import 'package:baby_care/features/auth/data/auth_repository.dart';
import 'package:baby_care/features/auth/presentation/state/auth/auth_bloc.dart';
import 'package:baby_care/features/banner/banner_cubit/banner_cubit.dart';
import 'package:baby_care/features/banner/data/banner_datasource.dart';
import 'package:baby_care/features/banner/data/banner_repo.dart';
import 'package:baby_care/features/home/presentation/state/home_cubit.dart';
import 'package:baby_care/features/media/data/media_datasource.dart';
import 'package:baby_care/features/media/data/media_repository.dart';
import 'package:baby_care/features/media/presentation/state/media_cubit.dart';
import 'package:baby_care/features/media/presentation/state/media_files_cubit.dart';
import 'package:baby_care/features/profile/data/profile_api.dart';
import 'package:baby_care/features/profile/data/profile_repository.dart';
import 'package:baby_care/features/profile/presentation/state/profile_cubit.dart';
import 'package:baby_care/features/subscriprion/data/subscription_payment_api.dart';
import 'package:baby_care/features/subscriprion/data/subscription_payment_repository_impl.dart';
import 'package:baby_care/features/subscriprion/domain/subscription_payment_repository.dart';
import 'package:baby_care/features/subscriprion/presentation/state/subscription/subscription_cubit.dart';
import 'package:baby_care/features/subscriprion/presentation/state/subscription_card_checkout/subscription_card_checkout_cubit.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../features/articles/presentation/state/article_category/article_category_cubit.dart';

final locator = GetIt.instance;
String documentsDir = '';

Future<void> initLocator() async {
  const secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );

  locator.registerLazySingleton<FlutterSecureStorage>(() => secureStorage);

  locator.registerLazySingleton<SecureStorage>(
    () => SecureStorage(secureStorage),
  );

  final sharedPrefs = await SharedPreferences.getInstance();

  locator.registerLazySingleton<SharedPreferences>(() => sharedPrefs);

  locator.registerLazySingleton<AppPreferences>(
    () => AppPreferences(locator()),
  );

  // Migrate language from SecureStorage → SharedPreferences once.
  final appPrefs = locator<AppPreferences>();
  if (!appPrefs.hasLanguageCode()) {
    final secureLang = await locator<SecureStorage>().getLanguage();
    if (secureLang != null && secureLang.isNotEmpty) {
      await appPrefs.setLanguageCode(secureLang);
    }
  } else {
    // Keep SecureStorage Lang header in sync with prefs.
    await locator<SecureStorage>().setLanguage(appPrefs.languageCode());
  }

  locator.registerLazySingleton<DioClient>(
    () => DioClient(
      secureStorage: locator<SecureStorage>(),
      baseUrl: ApiEndpoints.baseUrl, // ← заменить
    ),
  );

  ///datasource
  locator.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSource(locator()),
  );
  locator.registerLazySingleton<AppVersionApi>(() => AppVersionApi(locator()));
  locator.registerLazySingleton<AppVersionRepository>(
    () => AppVersionRepository(locator()),
  );

  locator.registerLazySingleton<ArticlesApi>(() => ArticlesApi(locator()));
  locator.registerLazySingleton<ProfileApi>(() => ProfileApi(locator()));
  locator.registerLazySingleton<SubscriptionPaymentApi>(
    () => SubscriptionPaymentApi(locator()),
  );
  locator.registerLazySingleton<BannerRemoteDataSource>(
    () => BannerRemoteDataSource(locator<DioClient>().dio),
  );
  locator.registerLazySingleton<MediaRemoteDataSource>(
    () => MediaRemoteDataSource(locator<DioClient>().dio),
  );

  ///repository
  locator.registerLazySingleton<AuthRepository>(
    () => AuthRepository(locator()),
  );
  locator.registerLazySingleton<ArticlesRepository>(
    () => ArticlesRepository(locator()),
  );
  locator.registerLazySingleton<ProfileRepository>(
    () => ProfileRepository(locator()),
  );
  locator.registerLazySingleton<SubscriptionPaymentRepository>(
    () => SubscriptionPaymentRepositoryImpl(locator<SubscriptionPaymentApi>()),
  );

  locator.registerLazySingleton<BannerRepository>(
    () => BannerRepository(locator()),
  );
  locator.registerLazySingleton<MediaRepository>(
    () => MediaRepository(locator()),
  );

  ///blocs
  locator.registerLazySingleton<ConnectivityCubit>(
    () => ConnectivityCubit(Connectivity()),
  );
  locator.registerSingleton<LanguageCubit>(LanguageCubit());
  locator.registerSingleton<AuthBloc>(AuthBloc(locator()));
  locator<AuthBloc>().add(CheckAuthEvent());

  locator.registerSingleton<ArticleCategoriesCubit>(
    ArticleCategoriesCubit(locator()),
  );
  locator.registerSingleton<ArticleSubCategoryCubit>(
    ArticleSubCategoryCubit(locator()),
  );
  locator.registerSingleton<ArticlesCubit>(ArticlesCubit(locator()));
  locator.registerSingleton<ProfileCubit>(ProfileCubit(locator()));
  locator.registerLazySingleton<BannerCubit>(() => BannerCubit(locator()));
  locator.registerLazySingleton<HomeCubit>(
    () => HomeCubit(locator<ArticlesRepository>(), locator<MediaRepository>()),
  );
  locator.registerLazySingleton<MediaCubit>(() => MediaCubit(locator()));
  locator.registerFactory<MediaFilesCubit>(() => MediaFilesCubit(locator()));
  locator.registerFactory<ArticleDetailsCubit>(
    () => ArticleDetailsCubit(locator()),
  );
  locator.registerFactory<SubscriptionCardCheckoutCubit>(
    () =>
        SubscriptionCardCheckoutCubit(locator<SubscriptionPaymentRepository>()),
  );
  locator.registerFactory<SubscriptionCubit>(
    () => SubscriptionCubit(locator<SubscriptionPaymentRepository>()),
  );
}
