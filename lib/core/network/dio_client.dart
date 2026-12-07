import 'package:dio/dio.dart';
import '../storage/secure_storage.dart';
import 'interceptors.dart';

class DioClient {
  final Dio dio;

  DioClient({required SecureStorage secureStorage, required String baseUrl})
    : dio = Dio(
        BaseOptions(
          baseUrl: baseUrl,
          connectTimeout: const Duration(seconds: 20),
          receiveTimeout: const Duration(seconds: 20),
          sendTimeout: const Duration(seconds: 20),
          headers: const {
            'Content-Type': 'application/json',
            'Accept': 'application/json',
          },
        ),
      ) {
    dio.interceptors.add(
      AuthInterceptor(dio: dio, secureStorage: secureStorage, baseUrl: baseUrl),
    );
  }
}

// class DioClient {
//   final Dio dio;
//   final SecureStorage secureStorage;
//
//   DioClient({
//     required this.secureStorage,
//     required String baseUrl,
//   }) : dio = Dio(
//     BaseOptions(
//       baseUrl: baseUrl,
//       connectTimeout: const Duration(seconds: 20),
//       receiveTimeout: const Duration(seconds: 20),
//       sendTimeout: const Duration(seconds: 20),
//       headers: {
//         'Content-Type': 'application/json',
//         'Accept': 'application/json',
//       },
//     ),
//   ) {
//     dio.interceptors.add(
//       AuthInterceptor(
//         dio: dio,
//         secureStorage: secureStorage,
//       ),
//     );
//
//     if (kDebugMode) {
//       dio.interceptors.add(
//         LogInterceptor(
//           requestBody: true,
//           responseBody: true,
//         ),
//       );
//     }
//   }
// }
