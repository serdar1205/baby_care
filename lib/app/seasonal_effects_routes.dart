import 'package:baby_care/core/ui/routes/routes_path.dart';

/// Screens where the seasonal overlay must stay hidden: the payment WebView
/// (a native platform view, where a Flutter overlay causes jank and is
/// inappropriate on a payment form) and the full-screen video player.
bool isSeasonalEffectHiddenOn(Uri location) {
  final path = location.path;
  if (path == AppRoutes.subscriptionPaymentWeb) return true;

  final videoSegment = AppRoutes.videoPlayer.split('/').first;
  return location.pathSegments.contains(videoSegment);
}
