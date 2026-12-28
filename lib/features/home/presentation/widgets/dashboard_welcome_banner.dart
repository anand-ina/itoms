import 'package:flutter/material.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/brand_pattern_background.dart';
import '../../constants/home_constants.dart';

class DashboardWelcomeBanner extends StatelessWidget {
  final String userName;
  final String dateText;

  const DashboardWelcomeBanner({
    super.key,
    required this.userName,
    required this.dateText,
  });

  @override
  Widget build(BuildContext context) {
    return BrandAccentCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      borderRadius: 14,
      patternIntensity: 0.9,
      child: Row(
        children: [
          const AppLogo(size: 48),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${HomeConstants.welcomePrefix}$userName',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${HomeConstants.overviewSubtitle}$dateText.',
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppTheme.textSecondary,
                    fontWeight: FontWeight.w400,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
