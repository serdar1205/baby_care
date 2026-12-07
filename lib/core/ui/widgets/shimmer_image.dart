import 'package:baby_care/core/constants/strings/app_strings.dart';
import 'package:baby_care/core/constants/strings/assets_manager.dart';
import 'package:baby_care/core/ui/theme/app_colors.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';

class ImageWithShimmer extends StatelessWidget {
  const ImageWithShimmer({
    super.key,
    required this.imageUrl,
    required this.width,
    required this.height,
  });

  final String? imageUrl;
  final double height;
  final double width;

  @override
  Widget build(BuildContext context) {
    return CachedNetworkImage(
      imageUrl: imageUrl ?? AppStrings.img,
      height: height,
      width: width,
      fit: BoxFit.contain,
      placeholder: (_, __) => Shimmer.fromColors(
        baseColor: Theme.of(context).cardColor,
        highlightColor: AppColors.success,
        child: SizedBox(
          height: height,
          width: width,
          child: Image.asset(ImageAssets.noImage, fit: BoxFit.contain),
        ),
      ),
      errorWidget: (_, __, ___) => SizedBox(
        height: height,
        width: width,
        child: Image.asset(ImageAssets.noImage, fit: BoxFit.contain),
      ),
    );
  }
}

// /// Shared Dio instance for image fetches. Catches connection errors (e.g.
// /// "Connection closed while receiving data") so they never reach the image
// /// pipeline and trigger HttpException in the framework.
// final _imageDio = Dio(
//   BaseOptions(
//     connectTimeout: const Duration(seconds: 15),
//     receiveTimeout: const Duration(seconds: 20),
//   ),
// );
//
// /// Optional authenticated Dio (e.g. from app locator). Set from app so
// /// /storage/ URLs that require auth load correctly.
// Dio? _customImageDio;
//
// /// Use this Dio for all image loads (e.g. [DioClient].dio). Call after [initLocator].
// void setImageDio(Dio? dio) {
//   _customImageDio = dio;
// }
//
// /// Global in-memory cache so the same URL is not re-fetched and all widgets
// /// get consistent bytes. Avoids duplicate in-flight requests and server throttling.
// final Map<String, Uint8List> _bytesCache = {};
// final Map<String, Future<Uint8List?>> _futureCache = {};
// const int _maxCacheEntries = 80;
//
// bool _looksLikeImage(Uint8List bytes) {
//   if (bytes.length < 12) return false;
//   // PNG
//   if (bytes[0] == 0x89 &&
//       bytes[1] == 0x50 &&
//       bytes[2] == 0x4E &&
//       bytes[3] == 0x47) {
//     return true;
//   }
//   // JPEG
//   if (bytes[0] == 0xFF && bytes[1] == 0xD8) return true;
//   // GIF
//   if (bytes[0] == 0x47 && bytes[1] == 0x49 && bytes[2] == 0x46) return true;
//   // WebP
//   if (bytes.length >= 12 &&
//       bytes[0] == 0x52 &&
//       bytes[1] == 0x49 &&
//       bytes[2] == 0x46 &&
//       bytes[3] == 0x46 &&
//       bytes[8] == 0x57 &&
//       bytes[9] == 0x45 &&
//       bytes[10] == 0x42 &&
//       bytes[11] == 0x50) {
//     return true;
//   }
//   return false;
// }
//
// Future<Uint8List?> _loadImageBytes(String url, Dio dio) async {
//   try {
//     final response = await dio.get<dynamic>(
//       url,
//       options: Options(responseType: ResponseType.bytes),
//     );
//     final data = response.data;
//     Uint8List? bytes;
//     if (data is Uint8List) {
//       bytes = data;
//     } else if (data is List<int>) {
//       bytes = Uint8List.fromList(data);
//     } else if (data is List) {
//       bytes = Uint8List.fromList(List<int>.from(data));
//     }
//     if (bytes == null || bytes.isEmpty) return null;
//     if (!_looksLikeImage(bytes)) return null;
//     return bytes;
//   } catch (_) {
//     return null;
//   }
// }
//
// /// Returns a future for the image bytes at [url], using global cache and
// /// shared in-flight requests so the same URL is only loaded once.
// Future<Uint8List?> _getImageFuture(String url) {
//   final key = url.trim();
//   final cached = _bytesCache[key];
//   if (cached != null) return Future<Uint8List?>.value(cached);
//   final inFlight = _futureCache[key];
//   if (inFlight != null) return inFlight;
//   final dio = _customImageDio ?? _imageDio;
//   final future = _loadImageBytes(key, dio).then((bytes) {
//     if (bytes != null && bytes.isNotEmpty) {
//       while (_bytesCache.length >= _maxCacheEntries) {
//         _bytesCache.remove(_bytesCache.keys.first);
//       }
//       _bytesCache[key] = bytes;
//     }
//     _futureCache.remove(key);
//     return bytes;
//   });
//   _futureCache[key] = future;
//   return future;
// }
//
// /// Network image with shimmer placeholder and error handling.
// /// Fetches image bytes with Dio and catches all connection/decode failures
// /// so they never surface as uncaught exceptions (e.g. HttpException).
// class ImageWithShimmer extends StatefulWidget {
//   const ImageWithShimmer({
//     super.key,
//     required this.imageUrl,
//     required this.width,
//     required this.height,
//   });
//
//   final String? imageUrl;
//   final double height;
//   final double width;
//
//   @override
//   State<ImageWithShimmer> createState() => _ImageWithShimmerState();
// }
//
// class _ImageWithShimmerState extends State<ImageWithShimmer> {
//   Future<Uint8List?>? _loadFuture;
//   String? _loadingUrl;
//
//   Future<Uint8List?> _futureFor(String url) {
//     if (_loadingUrl == url && _loadFuture != null) return _loadFuture!;
//     _loadingUrl = url;
//     _loadFuture = _getImageFuture(url);
//     return _loadFuture!;
//   }
//
//   @override
//   void didUpdateWidget(covariant ImageWithShimmer oldWidget) {
//     super.didUpdateWidget(oldWidget);
//     final url = widget.imageUrl?.trim();
//     if (url != _loadingUrl) {
//       _loadingUrl = null;
//       _loadFuture = null;
//     }
//   }
//
//   Widget _placeholder(BuildContext context) {
//     return Shimmer.fromColors(
//       baseColor: Theme.of(context).cardColor,
//       highlightColor: AppColors.success,
//       child: SizedBox(
//         height: widget.height,
//         width: widget.width,
//         child: Image.asset(ImageAssets.noImage, fit: BoxFit.contain),
//       ),
//     );
//   }
//
//   Widget _errorPlaceholder() {
//     return SizedBox(
//       height: widget.height,
//       width: widget.width,
//       child: Image.asset(ImageAssets.noImage, fit: BoxFit.contain),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     final url = widget.imageUrl?.trim();
//     if (url == null || url.isEmpty) {
//       return SizedBox(
//         height: widget.height,
//         width: widget.width,
//         child: _errorPlaceholder(),
//       );
//     }
//     return FutureBuilder<Uint8List?>(
//       future: _futureFor(url),
//       builder: (context, snapshot) {
//         if (snapshot.connectionState == ConnectionState.waiting) {
//           return SizedBox(
//             height: widget.height,
//             width: widget.width,
//             child: _placeholder(context),
//           );
//         }
//         final bytes = snapshot.data;
//         if (bytes == null || bytes.isEmpty) {
//           return _errorPlaceholder();
//         }
//         return Image.memory(
//           bytes,
//           width: widget.width,
//           height: widget.height,
//           fit: BoxFit.cover,
//           errorBuilder: (_, __, ___) => _errorPlaceholder(),
//         );
//       },
//     );
//   }
// }
