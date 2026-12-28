import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/constants/app_strings.dart';
import '../../../../core/widgets/app_logo.dart';
import '../../../../core/widgets/brand_pattern_background.dart';
import '../../../../core/widgets/custom_loader.dart';
import '../../../../shared_widgets/main_layout.dart';
import '../../../home/presentation/cubit/home_cubit.dart';
import '../../../home/presentation/cubit/home_state.dart';
import '../../constants/auth_constants.dart';
import '../cubit/auth_cubit.dart';
import '../widgets/change_password_dialog.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<_ProfileData> _loadProfile(BuildContext context) async {
    final homeState = context.read<HomeCubit>().state;
    final prefs = await SharedPreferences.getInstance();
    final user = homeState is HomeLoaded ? homeState.userDetails : null;

    final name = user?.name ?? prefs.getString(AppConstants.keyUserName);
    final username = user?.preferredUsername ??
        prefs.getString(AppConstants.keyPreferredUsername) ??
        AppStrings.notAvailable;
    final email = user?.email ??
        prefs.getString(AppConstants.keyUserEmail) ??
        AppStrings.notAvailable;
    final userId = user?.sub ??
        prefs.getString(AppConstants.keyUserId) ??
        AppStrings.notAvailable;
    final roles = prefs.getStringList(AppConstants.keyClientRoles) ??
        user?.groups ??
        const <String>[];

    return _ProfileData(
      displayName: (name != null && name.trim().isNotEmpty) ? name : username,
      username: username,
      email: email,
      userId: userId,
      roles: roles,
    );
  }

  Future<void> _handleLogout(BuildContext context) async {
    await context.read<AuthCubit>().logout();
    if (context.mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil(
        AppRoutes.login,
        (route) => false,
      );
    }
  }

  void _openChangePassword(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (_) => const ChangePasswordDialog(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      currentRoute: AppRoutes.profile,
      child: FutureBuilder<_ProfileData>(
        future: _loadProfile(context),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 80),
              child: CustomLoader(),
            );
          }

          final profile = snapshot.data!;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _ProfileHeaderCard(profile: profile),
              const SizedBox(height: 16),
              _ProfileSectionCard(
                title: AppStrings.accountDetailsTitle,
                children: [
                  _ProfileInfoRow(
                    icon: Icons.person_outline_rounded,
                    label: AppStrings.usernameField,
                    value: profile.username,
                  ),
                  const Divider(height: 20, color: AppTheme.borderColor),
                  _ProfileInfoRow(
                    icon: Icons.email_outlined,
                    label: AppStrings.emailField,
                    value: profile.email,
                  ),
                  const Divider(height: 20, color: AppTheme.borderColor),
                  _ProfileInfoRow(
                    icon: Icons.badge_outlined,
                    label: AppStrings.userIdField,
                    value: profile.userId,
                  ),
                  if (profile.roles.isNotEmpty) ...[
                    const Divider(height: 20, color: AppTheme.borderColor),
                    _ProfileInfoRow(
                      icon: Icons.verified_user_outlined,
                      label: AppStrings.rolesField,
                      value: profile.roles.join(', '),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              _ProfileSectionCard(
                title: AppStrings.securityActionsTitle,
                children: [
                  _ProfileActionTile(
                    icon: Icons.lock_reset_rounded,
                    iconColor: AppTheme.primaryBlue,
                    title: AuthConstants.changePasswordTitle,
                    subtitle: AppStrings.changePasswordSubtitle,
                    onTap: () => _openChangePassword(context),
                  ),
                  const Divider(height: 16, color: AppTheme.borderColor),
                  _ProfileActionTile(
                    icon: Icons.logout_rounded,
                    iconColor: Colors.redAccent,
                    title: AuthConstants.logoutTitle,
                    subtitle: AppStrings.logoutSubtitle,
                    isDestructive: true,
                    onTap: () => _handleLogout(context),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _ProfileData {
  final String displayName;
  final String username;
  final String email;
  final String userId;
  final List<String> roles;

  const _ProfileData({
    required this.displayName,
    required this.username,
    required this.email,
    required this.userId,
    required this.roles,
  });
}

class _ProfileHeaderCard extends StatelessWidget {
  final _ProfileData profile;

  const _ProfileHeaderCard({required this.profile});

  @override
  Widget build(BuildContext context) {
    return BrandAccentCard(
      padding: const EdgeInsets.all(18),
      borderRadius: 14,
      child: Row(
        children: [
          const AppLogo(size: 56),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  profile.displayName,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  AppStrings.profileSubtitle,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppTheme.textSecondary,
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

class _ProfileSectionCard extends StatelessWidget {
  final String title;
  final List<Widget> children;

  const _ProfileSectionCard({
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppTheme.borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
              color: AppTheme.textPrimary,
            ),
          ),
          const SizedBox(height: 14),
          ...children,
        ],
      ),
    );
  }
}

class _ProfileInfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;

  const _ProfileInfoRow({
    required this.icon,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppTheme.activeHighlightBlue,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, size: 18, color: AppTheme.primaryBlue),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 11.5,
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 13.5,
                  color: AppTheme.textPrimary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _ProfileActionTile extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool isDestructive;

  const _ProfileActionTile({
    required this.icon,
    required this.iconColor,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.isDestructive = false,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: iconColor.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(icon, size: 20, color: iconColor),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: isDestructive ? Colors.redAccent : AppTheme.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppTheme.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right_rounded,
              color: isDestructive ? Colors.redAccent : AppTheme.textSecondary,
            ),
          ],
        ),
      ),
    );
  }
}
