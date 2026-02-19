import 'package:baby_care/core/constants/strings/endpoints.dart';
import 'package:baby_care/core/network/dio_client.dart';
import 'package:baby_care/core/states/language_cubit.dart';
import 'package:baby_care/core/storage/secure_storage.dart';
import 'package:baby_care/feautures/articles/data/articles_api.dart';
import 'package:baby_care/feautures/articles/data/articles_repository.dart';
import 'package:baby_care/feautures/articles/presentation/state/article_subcategory/article_sub_category_cubit.dart';
import 'package:baby_care/feautures/auth/data/auth_datasource.dart';
import 'package:baby_care/feautures/auth/data/auth_repository.dart';
import 'package:baby_care/feautures/auth/presentation/state/auth/auth_bloc.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:hydrated_bloc/hydrated_bloc.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../feautures/articles/presentation/state/article_category/article_category_cubit.dart';

final locator = GetIt.instance;
String documentsDir = '';

Future<void> initLocator() async {
  const secureStorage = FlutterSecureStorage(
    aOptions: AndroidOptions(encryptedSharedPreferences: true),
  );



  locator.registerLazySingleton<FlutterSecureStorage>(() => secureStorage);

  locator.registerLazySingleton<SecureStorage>(() => SecureStorage(secureStorage));


  // final sharedPrefs = await SharedPreferences.getInstance();
  //
  // locator.registerLazySingleton<SharedPreferences>(() => sharedPrefs);

  // final database = await $FloorAppDataBase
  //     .databaseBuilder("app_db.db")
  //     .build();

  // locator.registerSingleton<AppDataBase>(database);

  locator.registerLazySingleton<DioClient>(
    () => DioClient(
      secureStorage: locator<SecureStorage>(),
      baseUrl: ApiEndpoints.baseUrl, // ← заменить
    ),
  );

  // locator.registerLazySingleton<AppPreferences>(
  //       () => AppPreferences(locator()),
  // );

  // locator.registerLazySingleton<GetFcmToken>(
  //       () => GetFcmToken(),
  // );

  ///datasource
  locator.registerLazySingleton<AuthRemoteDataSource>(
    () => AuthRemoteDataSource(locator()),
  );

  locator.registerLazySingleton<ArticlesApi>(
    () => ArticlesApi(locator()),
  );

  ///repository
  locator.registerLazySingleton<AuthRepository>(
    () => AuthRepository(locator()),
  );
  locator.registerLazySingleton<ArticlesRepository>(
    () => ArticlesRepository(locator()),
  );

  ///blocs
  locator.registerSingleton<LanguageCubit>(LanguageCubit());
  locator.registerSingleton<AuthBloc>(AuthBloc(locator()));
  locator<AuthBloc>().add(CheckAuthEvent());

  locator.registerSingleton<ArticleCategoriesCubit>(ArticleCategoriesCubit(locator()));
  locator.registerSingleton<ArticleSubCategoryCubit>(ArticleSubCategoryCubit(locator()));

}
