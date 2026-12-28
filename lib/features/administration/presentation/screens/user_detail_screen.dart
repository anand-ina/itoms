import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/widgets/brand_pattern_background.dart';
import '../../../../core/widgets/custom_loader.dart';
import '../../../../shared_widgets/custom_drawer.dart';
import '../../../../shared_widgets/custom_header.dart';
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
      create: (_) =>
          UserDetailCubit(repository: repository)..fetchUserDetailsAndRoles(user),
      child: _UserDetailView(user: user),
    );
  }
}

class _UserDetailView extends StatelessWidget {
  final UserDetailItemModel user;

  const _UserDetailView({required this.user});

  void _showEditRolesBottomSheet(
    BuildContext parentContext,
    UserDetailLoaded state,
  ) {
    final cubit = parentContext.read<UserDetailCubit>();
    showModalBottomSheet<void>(
      context: parentContext,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      sheetAnimationStyle: const AnimationStyle(
        duration: Duration(milliseconds: 340),
        reverseDuration: Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      ),
      builder: (_) => _EditRolesBottomSheet(
        cubit: cubit,
        allRoles: state.allClientRoles,
        assignedRoleIds: state.userRoles.map((r) => r.id).toSet(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BrandPatternBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const CustomHeader(),
        drawer: const CustomDrawer(currentRoute: AppRoutes.user),
        body: BlocConsumer<UserDetailCubit, UserDetailState>(
          listener: (context, state) {
            if (state is UserDetailLoaded && state.actionMessage != null) {
              final isError = state.actionMessage!.contains('Failed');
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    state.actionMessage!,
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  backgroundColor: isError
                      ? const Color(0xFFEF4444)
                      : const Color(0xFF10B981),
                  behavior: SnackBarBehavior.floating,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              );
            }
          },
          builder: (context, state) {
            if (state is UserDetailLoading || state is UserDetailInitial) {
              return const Center(
                child: CustomLoader(
                  message: 'Loading user details and roles...',
                  size: 76,
                ),
              );
            }

            if (state is UserDetailError) {
              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.error_outline_rounded,
                        size: 44,
                        color: Color(0xFFEF4444),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        state.message,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13.5,
                          color: Color(0xFF334155),
                        ),
                      ),
                      const SizedBox(height: 14),
                      ElevatedButton.icon(
                        onPressed: () => context
                            .read<UserDetailCubit>()
                            .fetchUserDetailsAndRoles(user),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text(UserManagementConstants.btnRetry),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppTheme.primaryBlue,
                          foregroundColor: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }

            if (state is UserDetailLoaded) {
              final loadedUser = state.user;
              final hasSelectedRoles = state.selectedRoleIds.isNotEmpty;

              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sticky Top Section: Breadcrumb + Compact Profile Card + Roles Header
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _UserBreadcrumbBar(
                          onBack: () => Navigator.of(context).pop(),
                        ),
                        const SizedBox(height: 8),
                        _UserProfileSummaryCard(
                          user: loadedUser,
                          onEditRoles: () =>
                              _showEditRolesBottomSheet(context, state),
                        ),
                        const SizedBox(height: 12),
                        _AssignedRolesHeader(
                          roleCount: state.userRoles.length,
                          selectedCount: state.selectedRoleIds.length,
                          isActionLoading: state.isActionLoading,
                          onUnassign: hasSelectedRoles
                              ? () => context
                                  .read<UserDetailCubit>()
                                  .unassignSelectedRoles()
                              : null,
                        ),
                        const SizedBox(height: 8),
                      ],
                    ),
                  ),

                  // Scrollable Assigned Roles List
                  Expanded(
                    child: state.userRoles.isEmpty
                        ? ListView(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                            children: const [_EmptyRolesCard()],
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                            physics: const BouncingScrollPhysics(),
                            itemCount: state.userRoles.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 8),
                            itemBuilder: (context, index) {
                              final role = state.userRoles[index];
                              final isSelected =
                                  state.selectedRoleIds.contains(role.id);
                              return _AssignedRoleCard(
                                role: role,
                                isSelected: isSelected,
                                onTap: () => context
                                    .read<UserDetailCubit>()
                                    .toggleRoleSelection(role.id),
                              );
                            },
                          ),
                  ),
                ],
              );
            }

            return const SizedBox.shrink();
          },
        ),
      ),
    );
  }
}

class _UserBreadcrumbBar extends StatelessWidget {
  final VoidCallback onBack;

  const _UserBreadcrumbBar({required this.onBack});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: onBack,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.all(7),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: const Icon(
              Icons.arrow_back_rounded,
              size: 18,
              color: Color(0xFF1E293B),
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                UserManagementConstants.userDetailsTitle,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.2,
                  color: Color(0xFF0F172A),
                ),
              ),
              Row(
                children: [
                  const Text(
                    UserManagementConstants.pageTitle,
                    style: TextStyle(
                      fontSize: 11,
                      color: Color(0xFF94A3B8),
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 14,
                    color: Color(0xFF94A3B8),
                  ),
                  InkWell(
                    onTap: onBack,
                    child: const Text(
                      'User Management',
                      style: TextStyle(
                        fontSize: 11,
                        color: AppTheme.primaryBlue,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  const Icon(
                    Icons.chevron_right_rounded,
                    size: 14,
                    color: Color(0xFF94A3B8),
                  ),
                  const Flexible(
                    child: Text(
                      'View Details',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 11,
                        color: Color(0xFF64748B),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _UserProfileSummaryCard extends StatelessWidget {
  final UserDetailItemModel user;
  final VoidCallback onEditRoles;

  const _UserProfileSummaryCard({
    required this.user,
    required this.onEditRoles,
  });

  static const List<List<Color>> _avatarGradients = [
    [Color(0xFF2563EB), Color(0xFF3B82F6)],
    [Color(0xFF7C3AED), Color(0xFF8B5CF6)],
    [Color(0xFF059669), Color(0xFF10B981)],
    [Color(0xFFD97706), Color(0xFFF59E0B)],
    [Color(0xFFE11D48), Color(0xFFFB7185)],
    [Color(0xFF0284C7), Color(0xFF38BDF8)],
    [Color(0xFF4F46E5), Color(0xFF6366F1)],
    [Color(0xFF0D9488), Color(0xFF14B8A6)],
  ];

  String _initials() {
    final f = user.firstName.trim();
    final l = user.lastName.trim();
    if (f.isNotEmpty && l.isNotEmpty) {
      return '${f[0]}${l[0]}'.toUpperCase();
    }
    final u = user.username.trim();
    if (u.isNotEmpty) {
      return u.substring(0, u.length >= 2 ? 2 : 1).toUpperCase();
    }
    return 'U';
  }

  @override
  Widget build(BuildContext context) {
    final isEnabled = user.enabled;
    final keyStr = user.id.isNotEmpty ? user.id : user.username;
    final hashVal = keyStr.isEmpty ? 0 : keyStr.hashCode.abs();
    final avatarColors = isEnabled
        ? _avatarGradients[hashVal % _avatarGradients.length]
        : const [Color(0xFF94A3B8), Color(0xFF64748B)];

    final fullName = '${user.firstName} ${user.lastName}'.trim();

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(14),
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: avatarColors.first, width: 4),
            ),
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Stack(
                    children: [
                      Container(
                        width: 46,
                        height: 46,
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
                            _initials(),
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w800,
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      Positioned(
                        right: 0,
                        bottom: 0,
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            color: isEnabled
                                ? const Color(0xFF10B981)
                                : const Color(0xFF94A3B8),
                            shape: BoxShape.circle,
                            border: Border.all(color: Colors.white, width: 2),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          fullName.isNotEmpty ? fullName : '@${user.username}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 1),
                        Text(
                          '@${user.username}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                            color: AppTheme.primaryBlue,
                          ),
                        ),
                        if (user.email.isNotEmpty) ...[
                          const SizedBox(height: 3),
                          Row(
                            children: [
                              const Icon(
                                Icons.email_outlined,
                                size: 12,
                                color: Color(0xFF64748B),
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  user.email,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11.5,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2.5,
                        ),
                        decoration: BoxDecoration(
                          color: isEnabled
                              ? const Color(0xFFF0FDF4)
                              : const Color(0xFFF1F5F9),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(
                            color: isEnabled
                                ? const Color(0xFFBBF7D0)
                                : const Color(0xFFE2E8F0),
                          ),
                        ),
                        child: Text(
                          isEnabled
                              ? UserManagementConstants.activeBadge
                              : UserManagementConstants.disabledBadge,
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w700,
                            color: isEnabled
                                ? const Color(0xFF15803D)
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 7,
                          vertical: 2,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(10),
                          border: Border.all(color: const Color(0xFFBFDBFE)),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified_rounded,
                              size: 11,
                              color: AppTheme.primaryBlue,
                            ),
                            SizedBox(width: 3),
                            Text(
                              UserManagementConstants.verifiedBadge,
                              style: TextStyle(
                                fontSize: 10,
                                fontWeight: FontWeight.w700,
                                color: AppTheme.primaryBlue,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 7,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: _ProfileMetaField(
                        label: UserManagementConstants.firstNameHeader,
                        value: user.firstName.isNotEmpty ? user.firstName : '-',
                      ),
                    ),
                    Container(
                      width: 1,
                      height: 22,
                      color: const Color(0xFFE2E8F0),
                      margin: const EdgeInsets.symmetric(horizontal: 10),
                    ),
                    Expanded(
                      child: _ProfileMetaField(
                        label: UserManagementConstants.lastNameHeader,
                        value: user.lastName.isNotEmpty ? user.lastName : '-',
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: onEditRoles,
                      icon: const Icon(Icons.edit_note_rounded, size: 16),
                      label: const Text(
                        UserManagementConstants.editRolesBtn,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppTheme.primaryBlue,
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                        minimumSize: const Size(0, 34),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfileMetaField extends StatelessWidget {
  final String label;
  final String value;

  const _ProfileMetaField({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 9,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.4,
            color: Color(0xFF94A3B8),
          ),
        ),
        const SizedBox(height: 1),
        Text(
          value,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.w700,
            color: Color(0xFF1E293B),
          ),
        ),
      ],
    );
  }
}

class _AssignedRolesHeader extends StatelessWidget {
  final int roleCount;
  final int selectedCount;
  final bool isActionLoading;
  final VoidCallback? onUnassign;

  const _AssignedRolesHeader({
    required this.roleCount,
    required this.selectedCount,
    required this.isActionLoading,
    required this.onUnassign,
  });

  @override
  Widget build(BuildContext context) {
    final hasSelection = selectedCount > 0;

    return Row(
      children: [
        const Text(
          UserManagementConstants.assignedRolesHeader,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w800,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(width: 6),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: AppTheme.primaryBlue.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '$roleCount',
            style: const TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w700,
              color: AppTheme.primaryBlue,
            ),
          ),
        ),
        const Spacer(),
        if (isActionLoading)
          const Padding(
            padding: EdgeInsets.only(right: 8),
            child: CustomDualRingLoader(size: 22),
          ),
        OutlinedButton.icon(
          onPressed: isActionLoading ? null : onUnassign,
          icon: Icon(
            Icons.delete_sweep_rounded,
            size: 16,
            color: hasSelection
                ? const Color(0xFFDC2626)
                : const Color(0xFF94A3B8),
          ),
          label: Text(
            hasSelection
                ? '${UserManagementConstants.btnConfirmUnassign} ($selectedCount)'
                : UserManagementConstants.unassignRoleBtn,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: hasSelection
                  ? const Color(0xFFDC2626)
                  : const Color(0xFF94A3B8),
            ),
          ),
          style: OutlinedButton.styleFrom(
            backgroundColor:
                hasSelection ? const Color(0xFFFEF2F2) : Colors.white,
            side: BorderSide(
              color: hasSelection
                  ? const Color(0xFFFECACA)
                  : const Color(0xFFE2E8F0),
            ),
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            minimumSize: const Size(0, 32),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(8),
            ),
          ),
        ),
      ],
    );
  }
}

class _AssignedRoleCard extends StatelessWidget {
  final ClientRoleItemModel role;
  final bool isSelected;
  final VoidCallback onTap;

  const _AssignedRoleCard({
    required this.role,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFEFF6FF) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? AppTheme.primaryBlue : const Color(0xFFE2E8F0),
          width: isSelected ? 1.5 : 1,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
            child: Row(
              children: [
                Checkbox(
                  value: isSelected,
                  activeColor: AppTheme.primaryBlue,
                  visualDensity: VisualDensity.compact,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4),
                  ),
                  side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.5),
                  onChanged: (_) => onTap(),
                ),
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppTheme.primaryBlue.withValues(alpha: 0.12)
                        : const Color(0xFFF1F5F9),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: Icon(
                    Icons.verified_user_rounded,
                    size: 18,
                    color: isSelected
                        ? AppTheme.primaryBlue
                        : const Color(0xFF64748B),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        role.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      if (role.description.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Text(
                          role.description,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 11.5,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _EmptyRolesCard extends StatelessWidget {
  const _EmptyRolesCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: const Column(
        children: [
          Icon(Icons.shield_outlined, size: 34, color: Color(0xFF94A3B8)),
          SizedBox(height: 8),
          Text(
            UserManagementConstants.noAssignedRolesFound,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w500,
              color: Color(0xFF64748B),
            ),
          ),
        ],
      ),
    );
  }
}

class _EditRolesBottomSheet extends StatefulWidget {
  final UserDetailCubit cubit;
  final List<ClientRoleItemModel> allRoles;
  final Set<String> assignedRoleIds;

  const _EditRolesBottomSheet({
    required this.cubit,
    required this.allRoles,
    required this.assignedRoleIds,
  });

  @override
  State<_EditRolesBottomSheet> createState() => _EditRolesBottomSheetState();
}

class _EditRolesBottomSheetState extends State<_EditRolesBottomSheet> {
  final TextEditingController _searchCtrl = TextEditingController();
  final Map<String, ClientRoleItemModel> _selectedNewRoles = {};
  String _query = '';
  bool _isSaving = false;

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveRoles() async {
    if (_selectedNewRoles.isEmpty || _isSaving) return;
    final navigator = Navigator.of(context);
    setState(() => _isSaving = true);

    final rolesToAssign = _selectedNewRoles.values
        .map(
          (r) => {
            'id': r.id,
            'name': r.name,
            'description': r.description,
          },
        )
        .toList();

    final success = await widget.cubit.assignRoles(rolesToAssign);
    if (!mounted) return;
    if (success) {
      navigator.pop();
    } else {
      setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxSheetHeight = MediaQuery.sizeOf(context).height * 0.84;
    final q = _query.trim().toLowerCase();
    final filteredRoles = q.isEmpty
        ? widget.allRoles
        : widget.allRoles.where((role) {
            return role.name.toLowerCase().contains(q) ||
                role.description.toLowerCase().contains(q);
          }).toList();

    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: TweenAnimationBuilder<double>(
          tween: Tween(begin: 0.96, end: 1.0),
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
          builder: (context, scale, sheetChild) {
            return Transform.scale(
              scale: scale,
              alignment: Alignment.bottomCenter,
              child: sheetChild,
            );
          },
          child: Container(
            constraints: BoxConstraints(maxWidth: 580, maxHeight: maxSheetHeight),
            decoration: const BoxDecoration(
              color: Color(0xFFF8FAFC),
              borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
            ),
            child: SafeArea(
              top: false,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const SizedBox(height: 10),
                  Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFCBD5E1),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 12, 14, 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(
                            Icons.admin_panel_settings_rounded,
                            color: AppTheme.primaryBlue,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                UserManagementConstants.addEditRolesTitle,
                                style: TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.3,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                UserManagementConstants.addEditRolesSubtext,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: _isSaving
                              ? null
                              : () => Navigator.of(context).pop(),
                          icon: const Icon(
                            Icons.close,
                            size: 20,
                            color: Color(0xFF64748B),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                    child: TextField(
                      controller: _searchCtrl,
                      onChanged: (val) => setState(() => _query = val),
                      decoration: InputDecoration(
                        hintText: UserManagementConstants.searchRolesPlaceholder,
                        hintStyle: const TextStyle(
                          fontSize: 13,
                          color: Color(0xFF94A3B8),
                        ),
                        prefixIcon: const Icon(
                          Icons.search_rounded,
                          size: 18,
                          color: Color(0xFF64748B),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: Color(0xFFE2E8F0)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide:
                              const BorderSide(color: AppTheme.primaryBlue),
                        ),
                      ),
                    ),
                  ),
                  const Divider(color: Color(0xFFE2E8F0), height: 1),
                  Flexible(
                    child: filteredRoles.isEmpty
                        ? const Padding(
                            padding: EdgeInsets.symmetric(vertical: 28),
                            child: Text(
                              'No roles found.',
                              style: TextStyle(
                                fontSize: 13,
                                color: Color(0xFF64748B),
                              ),
                            ),
                          )
                        : ListView.separated(
                            shrinkWrap: true,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 10,
                            ),
                            physics: const BouncingScrollPhysics(),
                            itemCount: filteredRoles.length,
                            separatorBuilder: (_, _) =>
                                const SizedBox(height: 6),
                            itemBuilder: (context, index) {
                              final role = filteredRoles[index];
                              final isAssigned =
                                  widget.assignedRoleIds.contains(role.id);
                              final isSelected =
                                  _selectedNewRoles.containsKey(role.id);

                              return Container(
                                decoration: BoxDecoration(
                                  color: isAssigned
                                      ? const Color(0xFFF1F5F9)
                                      : (isSelected
                                          ? const Color(0xFFEFF6FF)
                                          : Colors.white),
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(
                                    color: isSelected
                                        ? AppTheme.primaryBlue
                                        : const Color(0xFFE2E8F0),
                                    width: isSelected ? 1.5 : 1,
                                  ),
                                ),
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(12),
                                  onTap: (isAssigned || _isSaving)
                                      ? null
                                      : () {
                                          setState(() {
                                            if (isSelected) {
                                              _selectedNewRoles.remove(role.id);
                                            } else {
                                              _selectedNewRoles[role.id] = role;
                                            }
                                          });
                                        },
                                  child: Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 8,
                                    ),
                                    child: Row(
                                      children: [
                                        Checkbox(
                                          value: isAssigned || isSelected,
                                          visualDensity: VisualDensity.compact,
                                          activeColor: isAssigned
                                              ? const Color(0xFF94A3B8)
                                              : AppTheme.primaryBlue,
                                          shape: RoundedRectangleBorder(
                                            borderRadius:
                                                BorderRadius.circular(4),
                                          ),
                                          onChanged: (isAssigned || _isSaving)
                                              ? null
                                              : (val) {
                                                  setState(() {
                                                    if (val == true) {
                                                      _selectedNewRoles[
                                                          role.id] = role;
                                                    } else {
                                                      _selectedNewRoles
                                                          .remove(role.id);
                                                    }
                                                  });
                                                },
                                        ),
                                        const SizedBox(width: 4),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                role.name,
                                                maxLines: 1,
                                                overflow: TextOverflow.ellipsis,
                                                style: TextStyle(
                                                  fontSize: 13,
                                                  fontWeight: FontWeight.w700,
                                                  color: isAssigned
                                                      ? const Color(0xFF64748B)
                                                      : (isSelected
                                                          ? AppTheme.primaryBlue
                                                          : const Color(
                                                              0xFF0F172A,
                                                            )),
                                                ),
                                              ),
                                              if (role
                                                  .description.isNotEmpty) ...[
                                                const SizedBox(height: 1),
                                                Text(
                                                  role.description,
                                                  maxLines: 2,
                                                  overflow:
                                                      TextOverflow.ellipsis,
                                                  style: const TextStyle(
                                                    fontSize: 11.5,
                                                    color: Color(0xFF64748B),
                                                  ),
                                                ),
                                              ],
                                            ],
                                          ),
                                        ),
                                        if (isAssigned) ...[
                                          const SizedBox(width: 6),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 7,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFE2E8F0),
                                              borderRadius:
                                                  BorderRadius.circular(6),
                                            ),
                                            child: const Text(
                                              UserManagementConstants
                                                  .assignedBadge,
                                              style: TextStyle(
                                                fontSize: 10,
                                                fontWeight: FontWeight.w600,
                                                color: Color(0xFF475569),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                  ),
                  const Divider(color: Color(0xFFE2E8F0), height: 1),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(18, 12, 18, 14),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: _isSaving
                              ? null
                              : () => Navigator.of(context).pop(),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF475569),
                            side: const BorderSide(color: Color(0xFFCBD5E1)),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 18,
                              vertical: 11,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            UserManagementConstants.btnCancel,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed:
                              (_selectedNewRoles.isEmpty || _isSaving)
                                  ? null
                                  : _saveRoles,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryBlue,
                            disabledBackgroundColor: const Color(0xFFE2E8F0),
                            foregroundColor: Colors.white,
                            disabledForegroundColor: const Color(0xFF94A3B8),
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 20,
                              vertical: 11,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: _isSaving
                              ? const CustomDualRingLoader(
                                  size: 20,
                                  onDarkBackground: true,
                                )
                              : Text(
                                  _selectedNewRoles.isEmpty
                                      ? UserManagementConstants.btnSaveRoles
                                      : '${UserManagementConstants.btnSaveRoles} (${_selectedNewRoles.length})',
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                  ),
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
      ),
    );
  }
}
