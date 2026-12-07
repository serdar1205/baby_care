import 'package:flutter/widgets.dart';

/// UI hooks for 401/403, registered from the app shell.
///
/// The HTTP interceptor must not import feature screens (that cycle goes
/// through the service locator and Dio).
abstract final class AccessPrompts {
  static Future<void> Function(BuildContext context)? showLogin;
  static Future<void> Function(BuildContext context)? showPaywall;
  static void Function()? onSessionDropped;
}
