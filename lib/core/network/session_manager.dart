import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../app/routes/app_routes.dart';
import '../constants/app_strings.dart';

class SessionManager {
  SessionManager._();

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static bool _isHandlingUnauthorized = false;

  /// Decodes a JWT and returns true when missing, malformed, or past `exp`.
  static bool isTokenExpired(
    String? token, {
    Duration clockSkew = const Duration(seconds: 10),
  }) {
    if (token == null || token.trim().isEmpty) return true;
    final parts = token.split('.');
    if (parts.length != 3) return true;

    try {
      final normalized = base64Url.normalize(parts[1]);
      final payload =
          jsonDecode(utf8.decode(base64Url.decode(normalized)))
              as Map<String, dynamic>;
      final exp = payload['exp'];
      if (exp is! num) return false;
      final expiry = DateTime.fromMillisecondsSinceEpoch(
        exp.toInt() * 1000,
        isUtc: true,
      );
      return DateTime.now().toUtc().isAfter(expiry.subtract(clockSkew));
    } catch (_) {
      return true;
    }
  }

  /// Clears stored session data and routes back to Login once for concurrent 401s.
  static Future<void> handleUnauthorized({String? message}) async {
    if (_isHandlingUnauthorized) return;
    _isHandlingUnauthorized = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.clear();

      final navState = navigatorKey.currentState;
      if (navState != null) {
        final ctx = navState.context;
        navState.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
        if (ctx.mounted) {
          ScaffoldMessenger.maybeOf(ctx)
            ?..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(message ?? AppStrings.sessionExpiredMessage),
                backgroundColor: Colors.redAccent,
                behavior: SnackBarBehavior.floating,
              ),
            );
        }
      }
    } finally {
      Future<void>.delayed(
        const Duration(seconds: 2),
        () => _isHandlingUnauthorized = false,
      );
    }
  }
}
