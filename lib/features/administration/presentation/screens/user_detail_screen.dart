import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/widgets/custom_loader.dart';
import '../../../../shared_widgets/main_layout.dart';
import '../../constants/user_management_constants.dart';
import '../../data/models/client_role_item_model.dart';
import '../../data/models/user_detail_item_model.dart';
import '../../data/repositories/user_management_repository.dart';
import '../cubit/user_detail_cubit.dart';
import '../cubit/user_detail_state.dart';

class UserDetailScreen extends StatelessWidget {
  final UserDetailItemModel user;

  const UserDetailScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final repository = UserManagementRepository(apiClient: ApiClient());

    return BlocProvider<UserDetailCubit>(
      create: (_) => UserDetailCubit(repository: repository)..fetchUserDetailsAndRoles(user),
      child: const _UserDetailView(),
    );
  }
}

class _UserDetailView extends StatelessWidget {
  const _UserDetailView();

  void _showAddEditRolesModal(BuildContext parentContext, UserDetailLoaded state) {
    final cubit = parentContext.read<UserDetailCubit>();
    final assignedRoleIds = state.userRoles.map((r) => r.id).toSet();
    final selectedNewRoles = <String, ClientRoleItemModel>{};

    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final allRoles = state.allClientRoles;

            return Dialog(
              backgroundColor: const Color(0xFFF8FAFC),
              surfaceTintColor: const Color(0xFFF8FAFC),
              elevation: 12,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 680),
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Modal Header with Icon Badge
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2563EB).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.admin_panel_settings_rounded,
                                color: Color(0xFF2563EB),
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  UserManagementConstants.addEditRolesTitle,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w700,
                                    letterSpacing: -0.3,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  UserManagementConstants.addEditRolesSubtext,
                                  style: const TextStyle(
                                    fontSize: 9,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                        IconButton(
                          icon: Container(
                            padding: const EdgeInsets.all(4),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close, size: 18, color: Color(0xFF64748B)),
                          ),
                          onPressed: () => Navigator.of(dialogContext).pop(),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    const Divider(color: Color(0xFFE2E8F0), height: 1),
                    const SizedBox(height: 16),

                    // Grid Layout: 2 items per row for maximum text readability
                    Flexible(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        child: GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                            mainAxisExtent: 58,
                          ),
                          itemCount: allRoles.length,
                          itemBuilder: (context, index) {
                            final role = allRoles[index];
                            final isAlreadyAssigned = assignedRoleIds.contains(role.id);
                            final isCheckedNew = selectedNewRoles.containsKey(role.id);
                            final isChecked = isAlreadyAssigned || isCheckedNew;

                            return Container(
                              decoration: BoxDecoration(
                                color: isAlreadyAssigned
                                    ? const Color(0xFFF1F5F9)
                                    : (isCheckedNew ? const Color(0xFFEFF6FF) : Colors.white),
                                borderRadius: BorderRadius.circular(12),
                                border: Border.all(
                                  color: isCheckedNew
                                      ? const Color(0xFF2563EB)
                                      : (isAlreadyAssigned
                                          ? const Color(0xFFCBD5E1)
                                          : const Color(0xFFE2E8F0)),
                                  width: isCheckedNew ? 1.5 : 1,
                                ),
                                boxShadow: isCheckedNew
                                    ? [
                                        BoxShadow(
                                          color: const Color(0xFF2563EB).withValues(alpha: 0.12),
                                          blurRadius: 6,
                                          offset: const Offset(0, 2),
                                        ),
                                      ]
                                    : null,
                              ),
                              child: Material(
                                color: Colors.transparent,
                                borderRadius: BorderRadius.circular(12),
                                child: InkWell(
                                  onTap: isAlreadyAssigned
                                      ? null
                                      : () {
                                          setModalState(() {
                                            if (isCheckedNew) {
                                              selectedNewRoles.remove(role.id);
                                            } else {
                                              selectedNewRoles[role.id] = role;
                                            }
                                          });
                                        },
                                  borderRadius: BorderRadius.circular(12),
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 8),
                                    child: Row(
                                      children: [
                                        Transform.scale(
                                          scale: 0.85,
                                          child: Checkbox(
                                            value: isChecked,
                                            activeColor: isAlreadyAssigned
                                                ? const Color(0xFF94A3B8)
                                                : const Color(0xFF2563EB),
                                            shape: RoundedRectangleBorder(
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            onChanged: isAlreadyAssigned
                                                ? null
                                                : (val) {
                                                    setModalState(() {
                                                      if (val == true) {
                                                        selectedNewRoles[role.id] = role;
                                                      } else {
                                                        selectedNewRoles.remove(role.id);
                                                      }
                                                    });
                                                  },
                                          ),
                                        ),
                                        const SizedBox(width: 2),
                                        Expanded(
                                          child: Text(
                                            role.name,
                                            maxLines: 2,
                                            softWrap: true,
                                            style: TextStyle(
                                              fontSize: 9,
                                              height: .8,
                                              fontWeight: isChecked ? FontWeight.w700 : FontWeight.w600,
                                              color: isAlreadyAssigned
                                                  ? const Color(0xFF94A3B8)
                                                  : (isCheckedNew
                                                      ? const Color(0xFF2563EB)
                                                      : const Color(0xFF1E293B)),
                                            ),
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 10),

                    // Action Buttons (Cancel & Save)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: () => Navigator.of(dialogContext).pop(),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF475569),
                            side: const BorderSide(color: Color(0xFFCBD5E1)),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            UserManagementConstants.btnCancel,
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: selectedNewRoles.isNotEmpty
                              ? () async {
                                  final rolesToAssign = selectedNewRoles.values
                                      .map((r) => {
                                            'id': r.id,
                                            'name': r.name,
                                            'description': r.description,
                                          })
                                      .toList();

                                  final success = await cubit.assignRoles(rolesToAssign);
                                  if (success && dialogContext.mounted) {
                                    Navigator.of(dialogContext).pop();
                                  }
                                }
                              : null,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            disabledBackgroundColor: const Color(0xFFE2E8F0),
                            foregroundColor: Colors.white,
                            disabledForegroundColor: const Color(0xFF94A3B8),
                            elevation: 2,
                            shadowColor: const Color(0xFF2563EB).withValues(alpha: 0.3),
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Text(
                            'Save Roles',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  String _getInitials(String firstName, String lastName, String username) {
    if (firstName.trim().isNotEmpty && lastName.trim().isNotEmpty) {
      return '${firstName.trim()[0]}${lastName.trim()[0]}'.toUpperCase();
    } else if (username.trim().isNotEmpty) {
      final clean = username.trim();
      return clean.substring(0, clean.length >= 2 ? 2 : 1).toUpperCase();
    }
    return 'U';
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      currentRoute: AppRoutes.user,
      child: BlocConsumer<UserDetailCubit, UserDetailState>(
        listener: (context, state) {
          if (state is UserDetailLoaded && state.actionMessage != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.actionMessage!),
                backgroundColor: state.actionMessage!.contains('Failed')
                    ? const Color(0xFFEF4444)
                    : const Color(0xFF10B981),
                behavior: SnackBarBehavior.floating,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
              ),
            );
          }
        },
        builder: (context, state) {
          if (state is UserDetailLoading || state is UserDetailInitial) {
            return const Padding(
              padding: EdgeInsets.symmetric(vertical: 80),
              child: CustomLoader(message: 'Loading user details and roles...'),
            );
          } else if (state is UserDetailError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  children: [
                    const Icon(Icons.error_outline_rounded, size: 48, color: Color(0xFFEF4444)),
                    const SizedBox(height: 16),
                    Text(state.message),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        final loadedUser = (state as dynamic).user as UserDetailItemModel?;
                        if (loadedUser != null) {
                          context.read<UserDetailCubit>().fetchUserDetailsAndRoles(loadedUser);
                        }
                      },
                      child: const Text('Retry'),
                    ),
                  ],
                ),
              ),
            );
          } else if (state is UserDetailLoaded) {
            final user = state.user;
            final initials = _getInitials(user.firstName, user.lastName, user.username);
            final hasSelectedRoles = state.selectedRoleIds.isNotEmpty;
            final isEnabled = user.enabled;

            const avatarGradients = [
              [Color(0xFF2563EB), Color(0xFF3B82F6)], // Royal Blue
              [Color(0xFF7C3AED), Color(0xFF8B5CF6)], // Purple/Violet
              [Color(0xFF059669), Color(0xFF10B981)], // Emerald Green
              [Color(0xFFD97706), Color(0xFFF59E0B)], // Amber/Orange
              [Color(0xFFE11D48), Color(0xFFFB7185)], // Rose/Pink
              [Color(0xFF0284C7), Color(0xFF38BDF8)], // Sky Blue/Cyan
              [Color(0xFF4F46E5), Color(0xFF6366F1)], // Indigo
              [Color(0xFFC026D3), Color(0xFFE879F9)], // Fuchsia/Magenta
              [Color(0xFF0D9488), Color(0xFF14B8A6)], // Teal
            ];

            final keyStr = user.id.isNotEmpty ? user.id : user.username;
            final hashVal = keyStr.isEmpty ? 0 : keyStr.hashCode.abs();
            final avatarColors = isEnabled
                ? avatarGradients[hashVal % avatarGradients.length]
                : [const Color(0xFF94A3B8), const Color(0xFF64748B)];

            return SingleChildScrollView(
              physics: const BouncingScrollPhysics(),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Breadcrumb Navigation Header



                  // Top Action Title Row
                  Row(
                    children: [
                      InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        borderRadius: BorderRadius.circular(12),
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: const Icon(Icons.arrow_back_rounded, size: 20, color: Color(0xFF1E293B)),
                        ),
                      ),
                      const SizedBox(width: 12),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            UserManagementConstants.pageTitle,
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          Text(
                            'User profile configuration and permissions',
                            style: TextStyle(
                              fontSize: 10,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  Row(
                    children: [
                      const Text(
                        'Administration',
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF94A3B8),
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right_rounded, size: 14, color: Color(0xFF94A3B8)),
                      const SizedBox(width: 4),
                      InkWell(
                        onTap: () => Navigator.of(context).pop(),
                        child: const Text(
                          'User Management',
                          style: TextStyle(
                            fontSize: 10,
                            color: Color(0xFF2563EB),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      const SizedBox(width: 4),
                      const Icon(Icons.chevron_right_rounded, size: 14, color: Color(0xFF94A3B8)),
                      const SizedBox(width: 4),
                      const Text(
                        'View Details',
                        style: TextStyle(
                          fontSize: 10,
                          color: Color(0xFF64748B),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Hero Profile Card
                  Container(
                    width: double.infinity,
                    clipBehavior: Clip.antiAlias,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF0F172A).withValues(alpha: 0.05),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        // Top Colorful Gradient Header Banner Matching Avatar Color
                        Container(
                          height: 80,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              colors: [
                                avatarColors.first.withValues(alpha: 0.85),
                                avatarColors.last,
                              ],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                          ),
                        ),

                        // Overlapping Animated Avatar & Details
                        Transform.translate(
                          offset: const Offset(0, -42),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 24),
                            child: Column(
                              children: [
                                // Avatar Ring with Glowing Shadow
                                Container(
                                  width: 86,
                                  height: 86,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: Colors.white,
                                    boxShadow: [
                                      BoxShadow(
                                        color: avatarColors.first.withValues(alpha: 0.35),
                                        blurRadius: 16,
                                        offset: const Offset(0, 6),
                                      ),
                                    ],
                                  ),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: LinearGradient(
                                        colors: avatarColors,
                                        begin: Alignment.topLeft,
                                        end: Alignment.bottomRight,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        initials,
                                        style: const TextStyle(
                                          fontSize: 30,
                                          fontWeight: FontWeight.w800,
                                          color: Colors.white,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 12),

                                // Username Title
                                Text(
                                  '@${user.username}',
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF0F172A),
                                    letterSpacing: -0.3,
                                  ),
                                ),
                                const SizedBox(height: 4),

                                // Full Name Subtitle
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.person_outline_rounded, size: 14, color: Color(0xFF64748B)),
                                    const SizedBox(width: 4),
                                    Text(
                                      '${user.firstName} ${user.lastName}'.trim().isNotEmpty
                                          ? '${user.firstName} ${user.lastName}'.trim()
                                          : 'N/A',
                                      style: const TextStyle(
                                        fontSize: 14,
                                        color: Color(0xFF475569),
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 16),

                                // Email Pill Container
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFF8FAFC),
                                    borderRadius: BorderRadius.circular(30),
                                    border: Border.all(color: const Color(0xFFE2E8F0)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      const Icon(Icons.email_outlined, size: 15, color: Color(0xFF2563EB)),
                                      const SizedBox(width: 8),
                                      Text(
                                        user.email.isNotEmpty ? user.email : 'No email provided',
                                        style: const TextStyle(
                                          fontSize: 13,
                                          color: Color(0xFF334155),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 14),

                                // Status Badges Row
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    // Verified Badge
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFEFF6FF),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(color: const Color(0xFFBFDBFE)),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: const [
                                          Icon(Icons.verified_rounded, size: 14, color: Color(0xFF2563EB)),
                                          SizedBox(width: 6),
                                          Text(
                                            UserManagementConstants.verifiedBadge,
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF2563EB),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(width: 8),

                                    // Active / Inactive Status Badge
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                      decoration: BoxDecoration(
                                        color: isEnabled ? const Color(0xFFECFDF5) : const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(20),
                                        border: Border.all(
                                          color: isEnabled ? const Color(0xFFA7F3D0) : const Color(0xFFCBD5E1),
                                        ),
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Container(
                                            width: 7,
                                            height: 7,
                                            decoration: BoxDecoration(
                                              color: isEnabled ? const Color(0xFF10B981) : const Color(0xFF64748B),
                                              shape: BoxShape.circle,
                                            ),
                                          ),
                                          const SizedBox(width: 6),
                                          Text(
                                            isEnabled ? 'Active Account' : 'Disabled Account',
                                            style: TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.w700,
                                              color: isEnabled ? const Color(0xFF059669) : const Color(0xFF64748B),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 24),

                                // Edit Roles Primary Action Button
                                SizedBox(
                                  width: double.infinity,
                                  child: ElevatedButton.icon(
                                    onPressed: () => _showAddEditRolesModal(context, state),
                                    icon: const Icon(Icons.edit_note_rounded, size: 20),
                                    label: const Text(
                                      UserManagementConstants.editRolesBtn,
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF2563EB),
                                      foregroundColor: Colors.white,
                                      elevation: 3,
                                      shadowColor: const Color(0xFF2563EB).withValues(alpha: 0.35),
                                      padding: const EdgeInsets.symmetric(vertical: 14),
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  // Roles Section Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Assigned Roles',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.2,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2563EB).withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              '${state.userRoles.length}',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: Color(0xFF2563EB),
                              ),
                            ),
                          ),
                        ],
                      ),
                      ElevatedButton.icon(
                        onPressed: hasSelectedRoles
                            ? () => context.read<UserDetailCubit>().unassignSelectedRoles()
                            : null,
                        icon: Icon(
                          Icons.delete_sweep_rounded,
                          size: 18,
                          color: hasSelectedRoles ? Colors.white : const Color(0xFF94A3B8),
                        ),
                        label: Text(
                          UserManagementConstants.unassignRoleBtn,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: hasSelectedRoles ? Colors.white : const Color(0xFF94A3B8),
                          ),
                        ),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: hasSelectedRoles ? const Color(0xFFDC2626) : const Color(0xFFF1F5F9),
                          disabledBackgroundColor: const Color(0xFFF1F5F9),
                          elevation: hasSelectedRoles ? 2 : 0,
                          shadowColor: const Color(0xFFDC2626).withValues(alpha: 0.3),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                            side: BorderSide(
                              color: hasSelectedRoles ? const Color(0xFFDC2626) : const Color(0xFFE2E8F0),
                            ),
                          ),
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Roles List Cards
                  if (state.userRoles.isEmpty)
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(36),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        children: const [
                          Icon(Icons.shield_outlined, size: 40, color: Color(0xFF94A3B8)),
                          SizedBox(height: 10),
                          Text(
                            UserManagementConstants.noAssignedRolesFound,
                            style: TextStyle(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ],
                      ),
                    )
                  else
                    ListView.separated(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: state.userRoles.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 10),
                      itemBuilder: (context, index) {
                        final role = state.userRoles[index];
                        final isSelected = state.selectedRoleIds.contains(role.id);

                        return AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isSelected ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
                              width: isSelected ? 1.5 : 1,
                            ),
                            boxShadow: [
                              BoxShadow(
                                color: const Color(0xFF0F172A).withValues(alpha: 0.03),
                                blurRadius: 10,
                                offset: const Offset(0, 3),
                              ),
                            ],
                          ),
                          child: Material(
                            color: Colors.transparent,
                            borderRadius: BorderRadius.circular(16),
                            child: InkWell(
                              onTap: () {
                                context.read<UserDetailCubit>().toggleRoleSelection(role.id);
                              },
                              borderRadius: BorderRadius.circular(16),
                              child: Padding(
                                padding: const EdgeInsets.all(16),
                                child: Row(
                                  children: [
                                    Transform.scale(
                                      scale: 0.95,
                                      child: Checkbox(
                                        value: isSelected,
                                        activeColor: const Color(0xFF2563EB),
                                        shape: RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(5),
                                        ),
                                        side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.5),
                                        onChanged: (val) {
                                          context.read<UserDetailCubit>().toggleRoleSelection(role.id);
                                        },
                                      ),
                                    ),
                                    const SizedBox(width: 8),

                                    // Role Icon Badge
                                    Container(
                                      padding: const EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: isSelected
                                            ? const Color(0xFF2563EB).withValues(alpha: 0.1)
                                            : const Color(0xFFF1F5F9),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Icon(
                                        Icons.verified_user_rounded,
                                        size: 20,
                                        color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF64748B),
                                      ),
                                    ),
                                    const SizedBox(width: 14),

                                    // Role Info
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            role.name,
                                            style: const TextStyle(
                                              fontSize: 14,
                                              fontWeight: FontWeight.w700,
                                              color: Color(0xFF0F172A),
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          Text(
                                            role.description.isNotEmpty ? role.description : role.name,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Color(0xFF64748B),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  const SizedBox(height: 32),
                ],
              ),
            );
          }
          return const SizedBox.shrink();
        },
      ),
    );
  }
}
