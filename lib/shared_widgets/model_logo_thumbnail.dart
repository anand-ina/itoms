import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/api_constants.dart';
import '../core/constants/app_constants.dart';
import '../core/widgets/custom_loader.dart';

/// Displays a model logo thumbnail from a base64 data URI, relative server path,
/// or absolute URL, attaching Bearer auth headers for protected GTMS assets.
class ModelLogoThumbnail extends StatelessWidget {
  final String url;
  final double size;
  final double borderRadius;
  final Widget? fallback;

  const ModelLogoThumbnail({
    super.key,
    required this.url,
    this.size = 44,
    this.borderRadius = 10,
    this.fallback,
  });

  Future<Map<String, String>?> _authHeaders() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString(AppConstants.keyAccessToken);
    if (token == null || token.isEmpty) return null;
    return {'Authorization': 'Bearer $token'};
  }

  Widget _buildImageBox(Widget child) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(borderRadius),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final trimmed = url.trim();
    final fallbackWidget = fallback ??
        _buildImageBox(
          Icon(
            Icons.point_of_sale_rounded,
            color: const Color(0xFF64748B),
            size: size * 0.48,
          ),
        );

    if (trimmed.isEmpty) return fallbackWidget;

    if (trimmed.startsWith('data:image')) {
      final commaIndex = trimmed.indexOf(',');
      if (commaIndex != -1) {
        try {
          final bytes = base64Decode(trimmed.substring(commaIndex + 1));
          return _buildImageBox(
            Image.memory(
              bytes,
              fit: BoxFit.cover,
              errorBuilder: (_, _, _) => fallbackWidget,
            ),
          );
        } catch (_) {
          return fallbackWidget;
        }
      }
    }

    final resolvedUrl =
        trimmed.startsWith('http://') || trimmed.startsWith('https://')
            ? trimmed
            : '${ApiConstants.demoGtmsBaseUrl}${trimmed.startsWith('/') ? '' : '/'}$trimmed';

    if (!resolvedUrl.startsWith(ApiConstants.demoGtmsBaseUrl)) {
      return _buildImageBox(
        Image.network(
          resolvedUrl,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => fallbackWidget,
        ),
      );
    }

    return FutureBuilder<Map<String, String>?>(
      future: _authHeaders(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return _buildImageBox(
            Center(
              child: CustomDualRingLoader(size: (size * 0.62).clamp(18.0, 32.0)),
            ),
          );
        }

        return _buildImageBox(
          Image.network(
            resolvedUrl,
            headers: snapshot.data,
            fit: BoxFit.cover,
            errorBuilder: (_, _, _) => fallbackWidget,
          ),
        );
      },
    );
  }
}
