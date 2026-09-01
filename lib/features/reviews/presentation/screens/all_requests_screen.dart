import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/widgets/custom_loader.dart';
import '../../../../shared_widgets/main_layout.dart';
import '../../data/models/max_device_count_request_model.dart';
import '../../data/repositories/reviews_repository.dart';
import '../cubit/all_requests_cubit.dart';
import '../cubit/all_requests_state.dart';

class AllRequestsScreen extends StatelessWidget {
  const AllRequestsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = ReviewsRepository(apiClient: ApiClient());

    return BlocProvider<AllRequestsCubit>(
      create: (_) => AllRequestsCubit(repository: repository)..fetchRequests(),
      child: const _AllRequestsView(),
    );
  }
}

class _AllRequestsView extends StatefulWidget {
  const _AllRequestsView();

  @override
  State<_AllRequestsView> createState() => _AllRequestsViewState();
}

class _AllRequestsViewState extends State<_AllRequestsView> {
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
      context.read<AllRequestsCubit>().loadMoreRequests();
    }
  }

  void _showVisibleColumnsDialog(BuildContext parentContext, AllRequestsLoaded state) {
    final cubit = parentContext.read<AllRequestsCubit>();

    showModalBottomSheet(
      context: parentContext,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalContext) {
        return BlocProvider<AllRequestsCubit>.value(
          value: cubit,
          child: StatefulBuilder(
            builder: (context, setModalState) {
              final currentState = cubit.state is AllRequestsLoaded
                  ? cubit.state as AllRequestsLoaded
                  : state;

              final visibleCols = currentState.visibleColumns;
              final allSelected =
                  visibleCols.length == AllRequestsLoaded.defaultColumns.length;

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
                          'Visible Columns',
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
                    const Divider(color: Color(0xFFE2E8F0)),
                    CheckboxListTile(
                      title: const Text(
                        'Select All',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      value: allSelected,
                      activeColor: const Color(0xFF2563EB),
                      onChanged: (val) {
                        cubit.toggleAllColumns(val ?? false);
                        setModalState(() {});
                      },
                    ),
                    ...AllRequestsLoaded.defaultColumns.map((col) {
                      return CheckboxListTile(
                        title: Text(col, style: const TextStyle(fontSize: 14)),
                        value: visibleCols.contains(col),
                        activeColor: const Color(0xFF2563EB),
                        onChanged: (val) {
                          cubit.toggleColumnVisibility(col);
                          setModalState(() {});
                        },
                      );
                    }),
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

  void _handleAction(BuildContext context, MaxDeviceCountRequestModel request, String action) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$action action selected for ${request.moduleName}'),
        backgroundColor: action == 'Approve' ? const Color(0xFF10B981) : const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      currentRoute: AppRoutes.reviews,
      scrollController: _scrollController,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Breadcrumbs
          Row(
            children: const [
              Text(
                'Reviews',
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
                'All Requests',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Title & Subtitle Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Device Count Requests',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    'Review and approve terminal max count increase requests for merchants & stores',
                    style: TextStyle(
                      fontSize: 12,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Search Bar
          Container(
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
                      context.read<AllRequestsCubit>().searchRequests(val);
                    },
                    decoration: const InputDecoration(
                      hintText: 'Search by module name, ID, or status...',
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
                BlocBuilder<AllRequestsCubit, AllRequestsState>(
                  builder: (context, state) {
                    return IconButton(
                      icon: const Icon(Icons.tune_rounded, size: 20, color: Color(0xFF2563EB)),
                      onPressed: () {
                        if (state is AllRequestsLoaded) {
                          _showVisibleColumnsDialog(context, state);
                        }
                      },
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Filter Tabs Row: All, Pending, Approved, Rejected
          BlocBuilder<AllRequestsCubit, AllRequestsState>(
            builder: (context, state) {
              final activeTab = state is AllRequestsLoaded ? state.activeTab : 'All';
              final tabs = ['All', 'Pending', 'Approved', 'Rejected'];

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: tabs.map((tab) {
                    final isSelected = activeTab == tab;

                    return Container(
                      margin: const EdgeInsets.only(right: 8),
                      child: InkWell(
                        onTap: () {
                          context.read<AllRequestsCubit>().changeTab(tab);
                        },
                        borderRadius: BorderRadius.circular(20),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
                          decoration: BoxDecoration(
                            color: isSelected ? const Color(0xFF2563EB) : Colors.white,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(
                              color: isSelected ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
                            ),
                            boxShadow: isSelected
                                ? [
                                    BoxShadow(
                                      color: const Color(0xFF2563EB).withValues(alpha: 0.25),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ]
                                : [],
                          ),
                          child: Row(
                            children: [
                              Text(
                                tab,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                                  color: isSelected ? Colors.white : const Color(0xFF475569),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              );
            },
          ),
          const SizedBox(height: 20),

          // Cards List
          BlocBuilder<AllRequestsCubit, AllRequestsState>(
            builder: (context, state) {
              if (state is AllRequestsLoading || state is AllRequestsInitial) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 80),
                  child: CustomLoader(message: 'Loading requests...'),
                );
              } else if (state is AllRequestsError) {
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
                          onPressed: () => context.read<AllRequestsCubit>().fetchRequests(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              } else if (state is AllRequestsLoaded) {
                if (state.displayedRequests.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(48),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Text(
                      'No requests found.',
                      style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                    ),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: state.displayedRequests.length + (state.isLoadingMore ? 1 : 0),
                  separatorBuilder: (context, index) => const SizedBox(height: 4),
                  itemBuilder: (context, index) {
                    if (index == state.displayedRequests.length) {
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

                    final req = state.displayedRequests[index];

                    return _AnimatedRequestCard(
                      req: req,
                      state: state,
                      index: index,
                      onAction: (action) => _handleAction(context, req, action),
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

// Top-Level Animated Request Card
class _AnimatedRequestCard extends StatefulWidget {
  final MaxDeviceCountRequestModel req;
  final AllRequestsLoaded state;
  final int index;
  final Function(String action) onAction;

  const _AnimatedRequestCard({
    required this.req,
    required this.state,
    required this.index,
    required this.onAction,
  });

  @override
  State<_AnimatedRequestCard> createState() => _AnimatedRequestCardState();
}

class _AnimatedRequestCardState extends State<_AnimatedRequestCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  static const List<List<Color>> _cardGradients = [
    [Color(0xFF2563EB), Color(0xFF3B82F6)],
    [Color(0xFF7C3AED), Color(0xFF8B5CF6)],
    [Color(0xFF059669), Color(0xFF10B981)],
    [Color(0xFFD97706), Color(0xFFF59E0B)],
    [Color(0xFF0284C7), Color(0xFF38BDF8)],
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
    final req = widget.req;
    final state = widget.state;
    final visibleCols = state.visibleColumns;

    final showModuleType = visibleCols.contains('Module Type');
    final showModuleName = visibleCols.contains('Module Name');
    final showId = visibleCols.contains('ID');
    final showStatus = visibleCols.contains('Status');
    final showCurrent = visibleCols.contains('Current Count');
    final showRequested = visibleCols.contains('Requested Count');
    final showDate = visibleCols.contains('Created Date');

    final isPending = req.maxDeviceCountRequestStatus.toUpperCase() == 'PENDING';
    final isApproved = req.maxDeviceCountRequestStatus.toUpperCase() == 'APPROVED';
    final isRejected = req.maxDeviceCountRequestStatus.toUpperCase() == 'REJECTED';

    final hashVal = req.moduleName.isNotEmpty ? req.moduleName.hashCode.abs() : widget.index;
    final gradientColors = _cardGradients[hashVal % _cardGradients.length];

    final isStoreModule = req.moduleType.toUpperCase() == 'STORE';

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
          child: ClipRRect(
            borderRadius: BorderRadius.circular(18),
            child: Container(
              decoration: BoxDecoration(
                border: Border(
                  left: BorderSide(
                    color: gradientColors.first,
                    width: 5,
                  ),
                ),
              ),
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Top Row: Monogram Icon, Module Name, Module Tag & Status Badge
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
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
                        child: Center(
                          child: Icon(
                            isStoreModule ? Icons.store_rounded : Icons.storefront_rounded,
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (showModuleName)
                              Text(
                                req.moduleName.isNotEmpty ? req.moduleName : '-',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w800,
                                  color: Color(0xFF0F172A),
                                  letterSpacing: -0.3,
                                ),
                              ),
                            const SizedBox(height: 3),
                            Wrap(
                              spacing: 6,
                              runSpacing: 4,
                              children: [
                                if (showModuleType)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: isStoreModule ? const Color(0xFFFEF2F2) : const Color(0xFFEFF6FF),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: isStoreModule ? const Color(0xFFFECACA) : const Color(0xFFBFDBFE),
                                      ),
                                    ),
                                    child: Text(
                                      req.moduleType.toUpperCase(),
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: isStoreModule ? const Color(0xFFDC2626) : const Color(0xFF2563EB),
                                      ),
                                    ),
                                  ),
                                if (showId && req.id.isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF8FAFC),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: const Color(0xFFE2E8F0)),
                                    ),
                                    child: Text(
                                      'ID: ${req.truncatedId}',
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      if (showStatus)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(
                            color: isApproved
                                ? const Color(0xFFECFDF5)
                                : (isRejected ? const Color(0xFFFEF2F2) : const Color(0xFFFFFBEB)),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(
                              color: isApproved
                                  ? const Color(0xFFA7F3D0)
                                  : (isRejected ? const Color(0xFFFECACA) : const Color(0xFFFDE68A)),
                            ),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                isApproved
                                    ? Icons.check_circle_rounded
                                    : (isRejected ? Icons.cancel_rounded : Icons.hourglass_top_rounded),
                                size: 13,
                                color: isApproved
                                    ? const Color(0xFF059669)
                                    : (isRejected ? const Color(0xFFEF4444) : const Color(0xFFD97706)),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                req.maxDeviceCountRequestStatus.toUpperCase(),
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
                                  color: isApproved
                                      ? const Color(0xFF059669)
                                      : (isRejected ? const Color(0xFFDC2626) : const Color(0xFFB45309)),
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Middle Section: Device Max Count Comparison Container
                  if (showCurrent || showRequested) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: const Color(0xFFF1F5F9)),
                      ),
                      child: Row(
                        children: [
                          if (showCurrent)
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text(
                                    'CURRENT MAX',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF64748B),
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${req.currentDeviceMaxCount} devices',
                                    style: const TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w800,
                                      color: Color(0xFF475569),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (showCurrent && showRequested)
                            Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: Color(0xFFEFF6FF),
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.arrow_forward_rounded,
                                size: 16,
                                color: Color(0xFF2563EB),
                              ),
                            ),
                          if (showRequested)
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  const Text(
                                    'REQUESTED MAX',
                                    style: TextStyle(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF2563EB),
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${req.requestedDeviceMaxCount} devices',
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF2563EB),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  // Action Buttons for PENDING Requests (Direct Approve & Reject buttons)
                  if (isPending) ...[
                    Row(
                      children: [
                        Expanded(
                          child: InkWell(
                            onTap: () => widget.onAction('Approve'),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFECFDF5),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFFA7F3D0)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Icon(Icons.check_circle_outline_rounded, size: 16, color: Color(0xFF059669)),
                                  SizedBox(width: 6),
                                  Text(
                                    'Approve Request',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF059669),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: InkWell(
                            onTap: () => widget.onAction('Reject'),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFFFECACA)),
                              ),
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: const [
                                  Icon(Icons.cancel_outlined, size: 16, color: Color(0xFFEF4444)),
                                  SizedBox(width: 6),
                                  Text(
                                    'Reject Request',
                                    style: TextStyle(
                                      fontSize: 12.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFFEF4444),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                  ],

                  const Divider(color: Color(0xFFF1F5F9), height: 1),
                  const SizedBox(height: 10),

                  // Bottom Row: Created Date
                  if (showDate)
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined, size: 13, color: Color(0xFF94A3B8)),
                        const SizedBox(width: 5),
                        const Text(
                          'Requested On: ',
                          style: TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                        ),
                        Text(
                          req.formattedCreatedDate,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF0F172A),
                            fontWeight: FontWeight.w600,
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
