import 'package:flutter/material.dart';

import '../../app/theme/app_theme.dart';
import '../constants/app_assets.dart';
import '../constants/app_strings.dart';

class AppLogo extends StatelessWidget {
  final double size;
  final bool showShadow;

  const AppLogo({super.key, this.size = 44, this.showShadow = true});

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(size * 0.22);
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: radius,
        boxShadow: showShadow
            ? [
                BoxShadow(
                  color: AppTheme.primaryBlue.withValues(alpha: 0.16),
                  blurRadius: size * 0.24,
                  offset: const Offset(0, 3),
                ),
              ]
            : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Image.asset(
        AppAssets.appLogo,
        width: size,
        height: size,
        fit: BoxFit.cover,
      ),
    );
  }
}

class AppBrandHeader extends StatelessWidget {
  final double logoSize;
  final double titleSize;
  final String? subtitle;
  final Color? titleColor;
  final Color? subtitleColor;
  final MainAxisAlignment alignment;

  const AppBrandHeader({
    super.key,
    this.logoSize = 36,
    this.titleSize = 20,
    this.subtitle,
    this.titleColor,
    this.subtitleColor,
    this.alignment = MainAxisAlignment.start,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: alignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        AppLogo(size: logoSize),
        const SizedBox(width: 10),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            RichText(
              text: TextSpan(
                style: TextStyle(
                  fontSize: titleSize,
                  fontWeight: FontWeight.w900,
                  fontStyle: FontStyle.italic,
                  letterSpacing: -0.4,
                ),
                children: [
                  TextSpan(
                    text: AppStrings.brandShortName.substring(0, 1),
                    style: const TextStyle(color: AppTheme.accentOrange),
                  ),
                  TextSpan(
                    text: AppStrings.brandShortName.substring(1),
                    style: TextStyle(color: titleColor ?? AppTheme.primaryBlue),
                  ),
                ],
              ),
            ),
            if (subtitle != null)
              Text(
                subtitle!,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                  color: subtitleColor ?? AppTheme.textSecondary,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class AppBarLogo extends StatelessWidget {
  final double height;

  const AppBarLogo({super.key, this.height = 46});

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      AppAssets.appBarLogo,
      height: height,
      fit: BoxFit.contain,
    );
  }
}
