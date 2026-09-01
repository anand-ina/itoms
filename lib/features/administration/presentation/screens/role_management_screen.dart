import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/widgets/custom_loader.dart';
import '../../../../shared_widgets/main_layout.dart';
import '../../constants/role_management_constants.dart';
import '../../data/models/client_role_item_model.dart';
import '../../data/repositories/role_management_repository.dart';
import '../cubit/role_management_cubit.dart';
import '../cubit/role_management_state.dart';

class RoleManagementScreen extends StatelessWidget {
  const RoleManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = RoleManagementRepository(apiClient: ApiClient());

    return BlocProvider<RoleManagementCubit>(
      create: (_) => RoleManagementCubit(repository: repository)..fetchRoles(),
      child: const _RoleManagementView(),
    );
  }
}

class _RoleManagementView extends StatefulWidget {
  const _RoleManagementView();

  @override
  State<_RoleManagementView> createState() => _RoleManagementViewState();
}

class _RoleManagementViewState extends State<_RoleManagementView> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.hasClients &&
        _scrollController.position.pixels >= _scrollController.position.maxScrollExtent - 250) {
      context.read<RoleManagementCubit>().loadMoreRoles();
    }
  }

  void _showAddRoleDialog(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        return _AddNewRoleDialogContent(parentContext: parentContext);
      },
    );
  }

  void _showVisibleColumnsDialog(BuildContext parentContext, RoleManagementLoaded state) {
    final cubit = parentContext.read<RoleManagementCubit>();

    showModalBottomSheet(
      context: parentContext,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalContext) {
        return BlocProvider<RoleManagementCubit>.value(
          value: cubit,
          child: StatefulBuilder(
            builder: (context, setModalState) {
              final currentState = cubit.state is RoleManagementLoaded
                  ? cubit.state as RoleManagementLoaded
                  : state;

              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          RoleManagementConstants.visibleColumnsTitle,
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF1E293B),
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                          onPressed: () => Navigator.of(context).pop(),
                        ),
                      ],
                    ),
                    const Divider(),
                    CheckboxListTile(
                      title: const Text(RoleManagementConstants.roleNameHeader, style: TextStyle(fontSize: 14)),
                      value: currentState.showRoleName,
                      activeColor: const Color(0xFF2563EB),
                      onChanged: (val) {
                        cubit.toggleColumnVisibility(showRoleName: val);
                        setModalState(() {});
                      },
                    ),
                    CheckboxListTile(
                      title: const Text(RoleManagementConstants.roleDescriptionHeader, style: TextStyle(fontSize: 14)),
                      value: currentState.showRoleDescription,
                      activeColor: const Color(0xFF2563EB),
                      onChanged: (val) {
                        cubit.toggleColumnVisibility(showRoleDescription: val);
                        setModalState(() {});
                      },
                    ),
                    const SizedBox(height: 12),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      currentRoute: AppRoutes.role,
      scrollController: _scrollController,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Breadcrumbs
          Row(
            children: const [
              Text(
                'Administration',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(width: 6),
              Icon(Icons.chevron_right_rounded, size: 16, color: Color(0xFF94A3B8)),
              SizedBox(width: 6),
              Text(
                'Roles Management',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // Action Title Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    RoleManagementConstants.pageTitle,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    'Manage system roles and \naccess privileges',
                    style: TextStyle(
                      fontSize: 9,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Search Bar with Filter Button
          BlocBuilder<RoleManagementCubit, RoleManagementState>(
            builder: (context, state) {
              return Container(
                height: 50,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF0F172A).withValues(alpha: 0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    const Icon(Icons.search_rounded, size: 20, color: Color(0xFF64748B)),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _searchController,
                        onChanged: (val) {
                          context.read<RoleManagementCubit>().searchRoles(val);
                        },
                        decoration: const InputDecoration(
                          hintText: RoleManagementConstants.searchHint,
                          hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                          border: InputBorder.none,
                          enabledBorder: InputBorder.none,
                          focusedBorder: InputBorder.none,
                          isDense: true,
                          contentPadding: EdgeInsets.zero,
                        ),
                        style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B)),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.tune_rounded, size: 20, color: Color(0xFF2563EB)),
                      onPressed: () {
                        if (state is RoleManagementLoaded) {
                          _showVisibleColumnsDialog(context, state);
                        }
                      },
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 16),

          // Add Role Action Button matching Add User design
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: () => _showAddRoleDialog(context),
              icon: const Icon(Icons.add_circle_outline_rounded, size: 20, color: Colors.white),
              label: const Text(
                RoleManagementConstants.addRoleBtn,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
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
          const SizedBox(height: 20),

          // Roles List
          BlocBuilder<RoleManagementCubit, RoleManagementState>(
            builder: (context, state) {
              if (state is RoleManagementLoading || state is RoleManagementInitial) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 80),
                  child: CustomLoader(message: 'Loading client roles...'),
                );
              } else if (state is RoleManagementError) {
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
                          onPressed: () => context.read<RoleManagementCubit>().fetchRoles(),
                          child: const Text(RoleManagementConstants.btnRetry),
                        ),
                      ],
                    ),
                  ),
                );
              } else if (state is RoleManagementLoaded) {
                if (state.displayedRoles.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(48),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Text(
                      'No client roles found.',
                      style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                    ),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: state.displayedRoles.length + (state.isLoadingMore ? 1 : 0),
                  separatorBuilder: (context, index) => const SizedBox(height: 4),
                  itemBuilder: (context, index) {
                    if (index == state.displayedRoles.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Center(
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF2563EB)),
                          ),
                        ),
                      );
                    }

                    final role = state.displayedRoles[index];

                    return _AnimatedRoleCard(
                      role: role,
                      state: state,
                      index: index,
                    );
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
          const SizedBox(height: 32),
        ],
      ),
    );
  }
}

// Top-Level Add New Role Dialog Widget
class _AddNewRoleDialogContent extends StatefulWidget {
  final BuildContext parentContext;

  const _AddNewRoleDialogContent({required this.parentContext});

  @override
  State<_AddNewRoleDialogContent> createState() => _AddNewRoleDialogContentState();
}

class _AddNewRoleDialogContentState extends State<_AddNewRoleDialogContent> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _roleNameCtrl;
  late final TextEditingController _roleDescCtrl;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _roleNameCtrl = TextEditingController();
    _roleDescCtrl = TextEditingController();
  }

  @override
  void dispose() {
    _roleNameCtrl.dispose();
    _roleDescCtrl.dispose();
    super.dispose();
  }

  void _dismissKeyboardAndPop() {
    FocusScope.of(context).unfocus();
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop();
  }

  InputDecoration _dialogInputDecoration(String label, {IconData? prefixIcon, String? hintText}) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 18, color: const Color(0xFF64748B)) : null,
      labelStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.w500),
      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFEF4444), width: 1.5),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (didPop, result) {
        FocusScope.of(context).unfocus();
        FocusManager.instance.primaryFocus?.unfocus();
      },
      child: Dialog(
        backgroundColor: const Color(0xFFF8FAFC),
        surfaceTintColor: const Color(0xFFF8FAFC),
        elevation: 12,
        insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 20),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 520),
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.disabled,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Header with Icon Badge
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
                            children: const [
                              Text(
                                'Add New Role',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.3,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              SizedBox(height: 2),
                              Text(
                                'Create a new role with specific access privileges',
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      IconButton(
                        onPressed: _isSubmitting ? null : _dismissKeyboardAndPop,
                        icon: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.close, size: 18, color: Color(0xFF64748B)),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  const Divider(color: Color(0xFFE2E8F0), height: 1),
                  const SizedBox(height: 20),

                  // Role Name Input
                  TextFormField(
                    controller: _roleNameCtrl,
                    textCapitalization: TextCapitalization.words,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    decoration: _dialogInputDecoration(
                      RoleManagementConstants.roleNameHeader,
                      prefixIcon: Icons.shield_outlined,
                      hintText: RoleManagementConstants.hintRoleName,
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Role name is required';
                      }
                      final trimVal = val.trim();
                      if (trimVal.length < 3) {
                        return 'Role name must be at least 3 characters';
                      }
                      if (RegExp(r'^[0-9]+$').hasMatch(trimVal)) {
                        return 'Numbers only not allowed';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 14),

                  // Role Description Input
                  TextFormField(
                    controller: _roleDescCtrl,
                    maxLines: 3,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    decoration: _dialogInputDecoration(
                      RoleManagementConstants.roleDescriptionHeader,
                      prefixIcon: Icons.description_outlined,
                      hintText: RoleManagementConstants.hintRoleDescription,
                    ),
                    validator: (val) {
                      if (val == null || val.trim().isEmpty) {
                        return 'Role description is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // Action Buttons (Cancel & Save)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: _isSubmitting ? null : _dismissKeyboardAndPop,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF475569),
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Cancel',
                          style: TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: _isSubmitting
                            ? null
                            : () async {
                                if (!_formKey.currentState!.validate()) return;
                                setState(() => _isSubmitting = true);

                                final success = await widget.parentContext
                                    .read<RoleManagementCubit>()
                                    .createRole(
                                      name: _roleNameCtrl.text.trim(),
                                      description: _roleDescCtrl.text.trim(),
                                    );

                                if (context.mounted) {
                                  _dismissKeyboardAndPop();
                                  ScaffoldMessenger.of(widget.parentContext)
                                      .showSnackBar(
                                    SnackBar(
                                      content: Row(
                                        children: [
                                          Icon(
                                            success
                                                ? Icons.check_circle_rounded
                                                : Icons.error_outline_rounded,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 10),
                                          Text(
                                            success
                                                ? 'Client Role Created Successfully'
                                                : 'Failed to create role',
                                            style: const TextStyle(
                                                fontWeight: FontWeight.w600),
                                          ),
                                        ],
                                      ),
                                      backgroundColor: success
                                          ? const Color(0xFF10B981)
                                          : const Color(0xFFEF4444),
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(10),
                                      ),
                                    ),
                                  );
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF2563EB),
                          foregroundColor: Colors.white,
                          elevation: 2,
                          shadowColor:
                              const Color(0xFF2563EB).withValues(alpha: 0.3),
                          padding: const EdgeInsets.symmetric(
                              horizontal: 24, vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 18,
                                height: 18,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  valueColor:
                                      AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.add_rounded, size: 18),
                                  SizedBox(width: 6),
                                  Text(
                                    'Create Role',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ],
                              ),
                      ),
                    ],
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

// Top-Level Animated Role Card Item Widget
class _AnimatedRoleCard extends StatefulWidget {
  final ClientRoleItemModel role;
  final RoleManagementLoaded state;
  final int index;

  const _AnimatedRoleCard({
    required this.role,
    required this.state,
    required this.index,
  });

  @override
  State<_AnimatedRoleCard> createState() => _AnimatedRoleCardState();
}

class _AnimatedRoleCardState extends State<_AnimatedRoleCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  static const List<List<Color>> _roleGradients = [
    [Color(0xFF2563EB), Color(0xFF3B82F6)], // Blue
    [Color(0xFF7C3AED), Color(0xFF8B5CF6)], // Purple
    [Color(0xFF059669), Color(0xFF10B981)], // Emerald
    [Color(0xFFD97706), Color(0xFFF59E0B)], // Amber
    [Color(0xFF4F46E5), Color(0xFF6366F1)], // Indigo
    [Color(0xFFE11D48), Color(0xFFFB7185)], // Rose
  ];

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 350 + (widget.index % 5) * 60),
    );
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeOut);
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.1),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final role = widget.role;
    final state = widget.state;
    final hashVal = role.id.isNotEmpty ? role.id.hashCode.abs() : widget.index;
    final gradientColors = _roleGradients[hashVal % _roleGradients.length];

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                blurRadius: 14,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(18),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      // Role Shield Icon Badge with Gradient
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: LinearGradient(
                            colors: gradientColors,
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: gradientColors.first.withValues(alpha: 0.3),
                              blurRadius: 7,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: const Center(
                          child: Icon(
                            Icons.shield_outlined,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),

                      // Role Name & Optional Subtitle
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (state.showRoleName)
                              Text(
                                role.name.isNotEmpty ? role.name : '-',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.w700,
                                  color: Color(0xFF0F172A),
                                  letterSpacing: -0.2,
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // Role Description Container
                  if (state.showRoleDescription) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFF1F5F9)),
                      ),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.info_outline_rounded,
                            size: 15,
                            color: Color(0xFF64748B),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              role.description.isNotEmpty ? role.description : role.name,
                              style: const TextStyle(
                                fontSize: 12.5,
                                height: 1.3,
                                color: Color(0xFF475569),
                                fontWeight: FontWeight.w400,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
