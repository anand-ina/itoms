import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/widgets/custom_loader.dart';
import '../../../../shared_widgets/main_layout.dart';
import '../../../device_management/data/models/device_item_model.dart';
import '../../constants/reports_constants.dart';
import '../../data/repositories/reports_repository.dart';
import '../cubit/device_heart_beat_history_cubit.dart';
import '../cubit/device_heart_beat_history_state.dart';

class DeviceHeartBeatHistoryScreen extends StatelessWidget {
  const DeviceHeartBeatHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = ReportsRepository(apiClient: ApiClient());

    return BlocProvider<DeviceHeartBeatHistoryCubit>(
      create: (_) => DeviceHeartBeatHistoryCubit(repository: repository)..fetchHistory(),
      child: const _DeviceHeartBeatHistoryView(),
    );
  }
}

class _DeviceHeartBeatHistoryView extends StatefulWidget {
  const _DeviceHeartBeatHistoryView();

  @override
  State<_DeviceHeartBeatHistoryView> createState() => _DeviceHeartBeatHistoryViewState();
}

class _DeviceHeartBeatHistoryViewState extends State<_DeviceHeartBeatHistoryView> {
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
      context.read<DeviceHeartBeatHistoryCubit>().loadMoreHistory();
    }
  }

  void _showVisibleColumnsDialog(BuildContext parentContext, DeviceHeartBeatHistoryLoaded state) {
    final cubit = parentContext.read<DeviceHeartBeatHistoryCubit>();

    showModalBottomSheet(
      context: parentContext,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalContext) {
        return BlocProvider<DeviceHeartBeatHistoryCubit>.value(
          value: cubit,
          child: StatefulBuilder(
            builder: (context, setModalState) {
              final currentState = cubit.state is DeviceHeartBeatHistoryLoaded
                  ? cubit.state as DeviceHeartBeatHistoryLoaded
                  : state;

              final visibleCols = currentState.visibleColumns;
              final allSelected =
                  visibleCols.length == DeviceHeartBeatHistoryLoaded.defaultColumns.length;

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
                          ReportsConstants.visibleColumnsTitle,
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
                        ReportsConstants.selectAllOption,
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      value: allSelected,
                      activeColor: const Color(0xFF2563EB),
                      onChanged: (val) {
                        cubit.toggleAllColumns(val ?? false);
                        setModalState(() {});
                      },
                    ),
                    ...DeviceHeartBeatHistoryLoaded.defaultColumns.map((col) {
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

  void _showExportConfirmationDialog(BuildContext parentContext) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: const Color(0xFFF8FAFC),
          surfaceTintColor: const Color(0xFFF8FAFC),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2563EB).withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(Icons.file_download_rounded, color: Color(0xFF2563EB), size: 22),
                    ),
                    const SizedBox(width: 12),
                    const Text(
                      ReportsConstants.exportDialogTitle,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const Text(
                  ReportsConstants.exportDialogMessage,
                  style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF475569),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(ReportsConstants.cancelBtn, style: TextStyle(fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () async {
                        final path =
                            await parentContext.read<DeviceHeartBeatHistoryCubit>().exportToExcel();
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop();
                          ScaffoldMessenger.of(parentContext).showSnackBar(
                            SnackBar(
                              content: Text(path != null
                                  ? 'Data exported successfully ($path)'
                                  : 'Failed to export data'),
                              backgroundColor: path != null ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        elevation: 2,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(ReportsConstants.confirmExportBtn, style: TextStyle(fontWeight: FontWeight.w700)),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showDeviceDetailModal(BuildContext context, DeviceItemModel device) {
    showDialog(
      context: context,
      builder: (modalContext) {
        return Dialog(
          backgroundColor: const Color(0xFFF8FAFC),
          surfaceTintColor: const Color(0xFFF8FAFC),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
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
                          child: const Icon(Icons.favorite_rounded, color: Color(0xFF2563EB), size: 22),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Device Details',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                      onPressed: () => Navigator.of(modalContext).pop(),
                    ),
                  ],
                ),
                const Divider(color: Color(0xFFE2E8F0), height: 20),
                const SizedBox(height: 10),
                _detailRow(Icons.qr_code_scanner_rounded, 'Serial Number', device.serialNumber),
                _detailRow(Icons.storefront_outlined, 'Merchant Name', device.merchantName),
                _detailRow(Icons.store_rounded, 'Store Name', device.storeName),
                _detailRow(Icons.devices_other_rounded, 'Model Name', device.modelName),
                _detailRow(Icons.pin_rounded, 'Terminal ID', device.terminalId),
                _detailRow(Icons.calendar_today_outlined, 'Created Date', device.formattedCreatedDate),
                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerRight,
                  child: ElevatedButton(
                    onPressed: () => Navigator.of(modalContext).pop(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF2563EB),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    ),
                    child: const Text('Close', style: TextStyle(fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        children: [
          Icon(icon, size: 16, color: const Color(0xFF64748B)),
          const SizedBox(width: 8),
          Text('$label: ', style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), fontWeight: FontWeight.w500)),
          Expanded(
            child: Text(
              value.isNotEmpty ? value : '-',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      currentRoute: AppRoutes.deviceHeartBeatHistory,
      scrollController: _scrollController,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header & Breadcrumbs
          Row(
            children: const [
              Text(
                ReportsConstants.breadcrumbParent,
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
                'Device Heart Beat History',
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),

          // Title Row
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Device Heart Beat History',
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -0.3,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  Text(
                    'Historical ping logs and connection heartbeat timestamps',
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
                      context.read<DeviceHeartBeatHistoryCubit>().searchHistory(val);
                    },
                    decoration: const InputDecoration(
                      hintText: ReportsConstants.searchHint,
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
                BlocBuilder<DeviceHeartBeatHistoryCubit, DeviceHeartBeatHistoryState>(
                  builder: (context, state) {
                    return IconButton(
                      icon: const Icon(Icons.tune_rounded, size: 20, color: Color(0xFF2563EB)),
                      onPressed: () {
                        if (state is DeviceHeartBeatHistoryLoaded) {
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

          // Export Button Bar
          BlocBuilder<DeviceHeartBeatHistoryCubit, DeviceHeartBeatHistoryState>(
            builder: (context, state) {
              final isLoaded = state is DeviceHeartBeatHistoryLoaded;

              return Container(
                height: 52,
                width: double.infinity,
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                  boxShadow: [
                    BoxShadow(
                      color: const Color(0xFF2563EB).withValues(alpha: 0.3),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: InkWell(
                  onTap: isLoaded ? () => _showExportConfirmationDialog(context) : null,
                  borderRadius: BorderRadius.circular(14),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: const [
                      Icon(Icons.download_rounded, size: 20, color: Colors.white),
                      SizedBox(width: 8),
                      Text(
                        ReportsConstants.exportBtn,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
          const SizedBox(height: 20),

          // Heart Beat History List
          BlocBuilder<DeviceHeartBeatHistoryCubit, DeviceHeartBeatHistoryState>(
            builder: (context, state) {
              if (state is DeviceHeartBeatHistoryLoading || state is DeviceHeartBeatHistoryInitial) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 80),
                  child: CustomLoader(message: 'Loading heartbeat history...'),
                );
              } else if (state is DeviceHeartBeatHistoryError) {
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
                          onPressed: () => context.read<DeviceHeartBeatHistoryCubit>().fetchHistory(),
                          child: const Text('Retry'),
                        ),
                      ],
                    ),
                  ),
                );
              } else if (state is DeviceHeartBeatHistoryLoaded) {
                if (state.displayedDevices.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(48),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Text(
                      'No device heartbeat records found.',
                      style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                    ),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: state.displayedDevices.length + (state.isLoadingMore ? 1 : 0),
                  separatorBuilder: (context, index) => const SizedBox(height: 4),
                  itemBuilder: (context, index) {
                    if (index == state.displayedDevices.length) {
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

                    final device = state.displayedDevices[index];

                    return _AnimatedHeartBeatCard(
                      device: device,
                      state: state,
                      index: index,
                      onViewDetails: () => _showDeviceDetailModal(context, device),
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

// Top-Level Animated Heart Beat Card
class _AnimatedHeartBeatCard extends StatefulWidget {
  final DeviceItemModel device;
  final DeviceHeartBeatHistoryLoaded state;
  final int index;
  final VoidCallback onViewDetails;

  const _AnimatedHeartBeatCard({
    required this.device,
    required this.state,
    required this.index,
    required this.onViewDetails,
  });

  @override
  State<_AnimatedHeartBeatCard> createState() => _AnimatedHeartBeatCardState();
}

class _AnimatedHeartBeatCardState extends State<_AnimatedHeartBeatCard> with SingleTickerProviderStateMixin {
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
    final device = widget.device;
    final state = widget.state;
    final visibleCols = state.visibleColumns;

    final showSerial = visibleCols.contains('Serial Number');
    final showMerchant = visibleCols.contains('Merchant Name');
    final showStore = visibleCols.contains('Store Name');
    final showModel = visibleCols.contains('Model Name');
    final showCreatedTime = visibleCols.contains('Created Time');
    final showViewList = visibleCols.contains('View list');

    final hashVal = device.serialNumber.isNotEmpty ? device.serialNumber.hashCode.abs() : widget.index;
    final gradientColors = _cardGradients[hashVal % _cardGradients.length];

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
                  // Top Row: Heartbeat Monogram Icon, Serial Number & Eye View Button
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
                        child: const Center(
                          child: Icon(
                            Icons.favorite_rounded,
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
                            if (showSerial)
                              Text(
                                device.serialNumber.isNotEmpty ? device.serialNumber : '-',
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
                                if (showModel && device.modelName.isNotEmpty)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFEFF6FF),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(color: const Color(0xFFBFDBFE)),
                                    ),
                                    child: Text(
                                      device.modelName,
                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: Color(0xFF2563EB),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),

                      if (showViewList)
                        InkWell(
                          onTap: widget.onViewDetails,
                          borderRadius: BorderRadius.circular(10),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            decoration: BoxDecoration(
                              color: const Color(0xFFEFF6FF),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: const Color(0xFFBFDBFE)),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: const [
                                Icon(Icons.remove_red_eye_rounded, size: 15, color: Color(0xFF2563EB)),
                                SizedBox(width: 4),
                                Text(
                                  'View',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF2563EB),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Middle Section: Merchant & Store Name Container
                  if (showMerchant || showStore) ...[
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF8FAFC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFF1F5F9)),
                      ),
                      child: Column(
                        children: [
                          if (showMerchant && device.merchantName.isNotEmpty)
                            Row(
                              children: [
                                const Icon(Icons.storefront_outlined, size: 15, color: Color(0xFF2563EB)),
                                const SizedBox(width: 8),
                                const Text(
                                  'Merchant:',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    device.merchantName,
                                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                                  ),
                                ),
                              ],
                            ),
                          if (showMerchant && showStore && device.merchantName.isNotEmpty && device.storeName.isNotEmpty)
                            const SizedBox(height: 6),
                          if (showStore && device.storeName.isNotEmpty)
                            Row(
                              children: [
                                const Icon(Icons.store_rounded, size: 15, color: Color(0xFF059669)),
                                const SizedBox(width: 8),
                                const Text(
                                  'Store:',
                                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF64748B)),
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    device.storeName,
                                    style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700, color: Color(0xFF0F172A)),
                                  ),
                                ),
                              ],
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],

                  const Divider(color: Color(0xFFF1F5F9), height: 1),
                  const SizedBox(height: 10),

                  // Bottom Row: Created Time
                  if (showCreatedTime)
                    Row(
                      children: [
                        const Icon(Icons.calendar_today_outlined, size: 13, color: Color(0xFF94A3B8)),
                        const SizedBox(width: 5),
                        const Text(
                          'Created Time: ',
                          style: TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                        ),
                        Text(
                          device.formattedCreatedDate,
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
