import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/widgets/custom_loader.dart';
import '../../../../shared_widgets/main_layout.dart';
import '../../../../shared_widgets/model_logo_thumbnail.dart';
import '../../../acquirers/data/models/acquirer_item_model.dart';
import '../../constants/device_constants.dart';
import '../../data/models/device_item_model.dart';
import '../../data/models/merchant_item_model.dart';
import '../../data/models/model_item_model.dart';
import '../../data/models/store_item_model.dart';
import '../../data/repositories/device_management_repository.dart';
import '../cubit/device_management_cubit.dart';
import '../cubit/device_management_state.dart';

class DeviceManagementScreen extends StatelessWidget {
  const DeviceManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = DeviceManagementRepository(apiClient: ApiClient());

    return BlocProvider<DeviceManagementCubit>(
      create: (_) => DeviceManagementCubit(repository: repository)..fetchDevices(),
      child: const _DeviceManagementView(),
    );
  }
}

class _DeviceManagementView extends StatefulWidget {
  const _DeviceManagementView();

  @override
  State<_DeviceManagementView> createState() => _DeviceManagementViewState();
}

class _DeviceManagementViewState extends State<_DeviceManagementView> {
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
      context.read<DeviceManagementCubit>().loadMoreDevices();
    }
  }

  void _showAddEditDeviceDialog(
    BuildContext parentContext,
    DeviceManagementLoaded state, {
    DeviceItemModel? device,
  }) {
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
      builder: (_) => _AddEditDeviceDialogContent(
        parentContext: parentContext,
        initialState: state,
        device: device,
      ),
    );
  }

  void _showBlockConfirmationDialog(BuildContext parentContext, DeviceItemModel device, bool shouldBlock) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.block_rounded, color: Color(0xFF2563EB), size: 24),
                    SizedBox(width: 8),
                    Text(
                      DeviceConstants.blockDialogTitle,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  shouldBlock ? DeviceConstants.blockDialogMessage : DeviceConstants.unblockDialogMessage,
                  style: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF1E293B),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(DeviceConstants.cancelBtn),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () async {
                        final success = await parentContext
                            .read<DeviceManagementCubit>()
                            .toggleDeviceBlockStatus(device, shouldBlock);
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop();
                          ScaffoldMessenger.of(parentContext).showSnackBar(
                            SnackBar(
                              content: Text(
                                success
                                    ? 'Device details update successfully'
                                    : 'Failed to update device status',
                              ),
                              backgroundColor: success ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(DeviceConstants.confirmBtn),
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

  Future<bool> _confirmSwipeDelete(
    BuildContext parentContext,
    DeviceItemModel device,
  ) async {
    final messenger = ScaffoldMessenger.of(parentContext);
    final confirmed = await showDialog<bool>(
      context: parentContext,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Row(
                  children: [
                    Icon(Icons.warning_amber_rounded, color: Color(0xFFEF4444), size: 24),
                    SizedBox(width: 8),
                    Text(
                      DeviceConstants.deleteDialogTitle,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                const Text(
                  DeviceConstants.deleteDialogMessage,
                  style: TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 22),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(false),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF1E293B),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text(DeviceConstants.cancelBtn),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(true),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEF4444),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text(DeviceConstants.deleteBtn),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (confirmed != true || !parentContext.mounted) return false;
    final response = await parentContext
        .read<DeviceManagementCubit>()
        .deleteSelectedDevicesToReduceMaxCount([device.serialNumber]);
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          response.isSuccess
              ? (response.message.isNotEmpty
                    ? response.message
                    : 'Device deleted successfully')
              : response.message,
        ),
        backgroundColor:
            response.isSuccess ? const Color(0xFF10B981) : const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
    return response.isSuccess;
  }

  void _showDeleteConfirmationDialog(BuildContext parentContext, List<String> serialNumbers) {
    final count = serialNumbers.length;
    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.warning_amber_rounded, color: Color(0xFFEF4444), size: 24),
                    SizedBox(width: 8),
                    Text(
                      DeviceConstants.deleteDevicesDialogTitle,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  DeviceConstants.deleteDevicesDialogMessage(count),
                  style: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF1E293B),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(DeviceConstants.cancelBtn),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: () async {
                        final response = await parentContext
                            .read<DeviceManagementCubit>()
                            .deleteSelectedDevicesToReduceMaxCount(serialNumbers);
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop();
                          ScaffoldMessenger.of(parentContext).showSnackBar(
                            SnackBar(
                              content: Text(
                                response.isSuccess
                                    ? (response.message.isNotEmpty ? response.message : 'Devices deleted successfully')
                                    : response.message,
                              ),
                              backgroundColor: response.isSuccess ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFEF4444),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                      child: const Text(DeviceConstants.deleteBtn),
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

  void _showBulkBlockUnblockDialog(BuildContext parentContext, List<String> serialNumbers) {
    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        return Dialog(
          backgroundColor: Colors.white,
          surfaceTintColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          child: Container(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: const [
                    Icon(Icons.block_rounded, color: Color(0xFF2563EB), size: 24),
                    SizedBox(width: 8),
                    Text(
                      DeviceConstants.blockDialogTitle,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF1E293B),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Select action for ${serialNumbers.length} selected device(s):',
                  style: const TextStyle(fontSize: 14, color: Color(0xFF64748B)),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    OutlinedButton(
                      onPressed: () => Navigator.of(dialogContext).pop(),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFF1E293B),
                        side: const BorderSide(color: Color(0xFFCBD5E1)),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text(DeviceConstants.cancelBtn),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: () async {
                        final response = await parentContext
                            .read<DeviceManagementCubit>()
                            .bulkBlockOrUnblock(serialNumbers, false);
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop();
                          ScaffoldMessenger.of(parentContext).showSnackBar(
                            SnackBar(
                              content: Text(
                                response.message.isNotEmpty
                                    ? response.message
                                    : 'Devices unblocked successfully',
                              ),
                              backgroundColor: response.isSuccess ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF64748B),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text(DeviceConstants.btnUnblock),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: () async {
                        final response = await parentContext
                            .read<DeviceManagementCubit>()
                            .bulkBlockOrUnblock(serialNumbers, true);
                        if (dialogContext.mounted) {
                          Navigator.of(dialogContext).pop();
                          ScaffoldMessenger.of(parentContext).showSnackBar(
                            SnackBar(
                              content: Text(
                                response.message.isNotEmpty ? response.message : 'Devices blocked successfully',
                              ),
                              backgroundColor: response.isSuccess ? const Color(0xFF10B981) : const Color(0xFFEF4444),
                              behavior: SnackBarBehavior.floating,
                              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                      ),
                      child: const Text(DeviceConstants.btnBlock),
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

  void _showSwapDeviceDialog(BuildContext parentContext, DeviceItemModel device) {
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
      builder: (_) => _SwapDeviceSheetContent(
        parentContext: parentContext,
        device: device,
      ),
    );
  }

  void _showVisibleColumnsDialog(BuildContext parentContext, DeviceManagementLoaded state) {
    final cubit = parentContext.read<DeviceManagementCubit>();

    showModalBottomSheet(
      context: parentContext,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (modalContext) {
        return BlocProvider<DeviceManagementCubit>.value(
          value: cubit,
          child: StatefulBuilder(
            builder: (context, setModalState) {
              final currentState = cubit.state is DeviceManagementLoaded
                  ? cubit.state as DeviceManagementLoaded
                  : state;

              final visibleCols = currentState.visibleColumns;
              final allSelected = visibleCols.length == DeviceManagementLoaded.defaultColumns.length;

              return SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text(
                          DeviceConstants.visibleColumnsTitle,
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
                        DeviceConstants.selectAllOption,
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
                      ),
                      value: allSelected,
                      activeColor: const Color(0xFF2563EB),
                      onChanged: (val) {
                        cubit.toggleAllColumns(val ?? false);
                        setModalState(() {});
                      },
                    ),
                    ...DeviceManagementLoaded.defaultColumns.map((col) {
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
                ),
              );
            },
          ),
        );
      },
    );
  }

  void _showUploadDevicesDialog(BuildContext parentContext) {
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
                            Icons.cloud_upload_rounded,
                            color: Color(0xFF2563EB),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        const Text(
                          'Upload Devices',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                      ],
                    ),
                    IconButton(
                      icon: const Icon(Icons.close, color: Color(0xFF64748B)),
                      onPressed: () => Navigator.of(dialogContext).pop(),
                    ),
                  ],
                ),
                const Divider(color: Color(0xFFE2E8F0), height: 20),
                const SizedBox(height: 12),
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(vertical: 36, horizontal: 16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFCBD5E1), style: BorderStyle.solid),
                  ),
                  child: Column(
                    children: const [
                      Icon(Icons.cloud_upload_outlined, size: 40, color: Color(0xFF2563EB)),
                      SizedBox(height: 10),
                      Text(
                        'Upload File',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'Click to choose file (only .xlsx file)',
                        style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Align(
                  alignment: Alignment.centerRight,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(dialogContext).pop(),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: const Color(0xFF475569),
                      side: const BorderSide(color: Color(0xFFCBD5E1)),
                      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text(DeviceConstants.cancelBtn, style: TextStyle(fontWeight: FontWeight.w600)),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      currentRoute: AppRoutes.device,
      scrollController: _scrollController,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          // Header & Breadcrumbs
          const Row(
            children: [
              Text(
                DeviceConstants.breadcrumbParent,
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(width: 6),
              Icon(
                Icons.chevron_right_rounded,
                size: 16,
                color: Color(0xFF94A3B8),
              ),
              SizedBox(width: 6),
              Text(
                DeviceConstants.breadcrumbChild,
                style: TextStyle(
                  fontSize: 12,
                  color: Color(0xFF64748B),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),

          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                DeviceConstants.pageTitle,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -0.3,
                  color: Color(0xFF0F172A),
                ),
              ),
              SizedBox(height: 2),
              Text(
                DeviceConstants.pageSubtitle,
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // Search Bar
          Container(
            height: 42,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            padding: const EdgeInsets.only(left: 12, right: 4),
            child: Row(
              children: [
                const Icon(Icons.search_rounded, size: 18, color: Color(0xFF64748B)),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    onChanged: (val) {
                      context.read<DeviceManagementCubit>().searchDevices(val);
                    },
                    decoration: const InputDecoration(
                      hintText: DeviceConstants.searchHint,
                      hintStyle: TextStyle(color: Color(0xFF94A3B8), fontSize: 13),
                      filled: false,
                      fillColor: Colors.transparent,
                      hoverColor: Colors.transparent,
                      focusColor: Colors.transparent,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: const TextStyle(fontSize: 13, color: Color(0xFF1E293B)),
                  ),
                ),
                BlocBuilder<DeviceManagementCubit, DeviceManagementState>(
                  builder: (context, state) {
                    return IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.tune_rounded, size: 18, color: AppTheme.primaryBlue),
                      onPressed: () {
                        if (state is DeviceManagementLoaded) {
                          _showVisibleColumnsDialog(context, state);
                        }
                      },
                    );
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),

          // Compact Action Bar (Upload & Add normally; Delete & Block only on long-press selection)
          BlocBuilder<DeviceManagementCubit, DeviceManagementState>(
            builder: (context, state) {
              final loadedState = state is DeviceManagementLoaded ? state : null;
              final selectedIds = loadedState?.selectedDeviceIds ?? const <String>{};
              final hasSelection = loadedState != null && selectedIds.isNotEmpty;

              return AnimatedSwitcher(
                duration: const Duration(milliseconds: 200),
                child: hasSelection
                    ? Column(
                        key: const ValueKey('selection-actions'),
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: const Color(0xFFE2E8F0)),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  DeviceConstants.selectedCountLabel(selectedIds.length),
                                  style: const TextStyle(
                                    fontSize: 12.5,
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF0F172A),
                                  ),
                                ),
                                InkWell(
                                  onTap: () => context
                                      .read<DeviceManagementCubit>()
                                      .clearSelection(),
                                  borderRadius: BorderRadius.circular(6),
                                  child: const Padding(
                                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                    child: Text(
                                      DeviceConstants.clearSelectionLabel,
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF64748B),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                child: _DeviceCompactActionButton(
                                  icon: Icons.delete_outline_rounded,
                                  label: DeviceConstants.deleteBtn,
                                  outlined: true,
                                  accentColor: const Color(0xFFEF4444),
                                  borderColor: const Color(0xFFFECACA),
                                  onTap: () {
                                    final selectedSerials = loadedState.allDevices
                                        .where((d) => selectedIds.contains(d.id))
                                        .map((d) => d.serialNumber)
                                        .where((sn) => sn.isNotEmpty)
                                        .toList();
                                    if (selectedSerials.isNotEmpty) {
                                      _showDeleteConfirmationDialog(context, selectedSerials);
                                    }
                                  },
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _DeviceCompactActionButton(
                                  icon: Icons.block_rounded,
                                  label: DeviceConstants.blockUnblockBtn,
                                  outlined: true,
                                  accentColor: const Color(0xFF334155),
                                  borderColor: const Color(0xFFCBD5E1),
                                  onTap: () {
                                    final selectedSerials = loadedState.allDevices
                                        .where((d) => selectedIds.contains(d.id))
                                        .map((d) => d.serialNumber)
                                        .where((sn) => sn.isNotEmpty)
                                        .toList();
                                    if (selectedSerials.isNotEmpty) {
                                      _showBulkBlockUnblockDialog(context, selectedSerials);
                                    }
                                  },
                                ),
                              ),
                            ],
                          ),
                        ],
                      )
                    : Row(
                        key: const ValueKey('default-actions'),
                        children: [
                          Expanded(
                            child: _DeviceCompactActionButton(
                              icon: Icons.cloud_upload_outlined,
                              label: DeviceConstants.uploadBtn,
                              outlined: true,
                              accentColor: const Color(0xFF334155),
                              borderColor: const Color(0xFFCBD5E1),
                              onTap: () => _showUploadDevicesDialog(context),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: _DeviceCompactActionButton(
                              icon: Icons.add_circle_outline_rounded,
                              label: DeviceConstants.addBtn,
                              outlined: false,
                              accentColor: AppTheme.primaryBlue,
                              onTap: loadedState != null
                                  ? () => _showAddEditDeviceDialog(context, loadedState)
                                  : null,
                            ),
                          ),
                        ],
                      ),
              );
            },
          ),
          const SizedBox(height: 10),

          // Device Cards List
          BlocBuilder<DeviceManagementCubit, DeviceManagementState>(
            builder: (context, state) {
              if (state is DeviceManagementLoading || state is DeviceManagementInitial) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 60),
                  child: CustomLoader(message: DeviceConstants.loadingDevices),
                );
              } else if (state is DeviceManagementError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        const Icon(Icons.error_outline_rounded, size: 42, color: Color(0xFFEF4444)),
                        const SizedBox(height: 12),
                        Text(state.message),
                        const SizedBox(height: 12),
                        ElevatedButton(
                          onPressed: () => context.read<DeviceManagementCubit>().fetchDevices(),
                          child: const Text(DeviceConstants.btnRetry),
                        ),
                      ],
                    ),
                  ),
                );
              } else if (state is DeviceManagementLoaded) {
                if (state.displayedDevices.isEmpty) {
                  return Container(
                    padding: const EdgeInsets.all(32),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Text(
                      DeviceConstants.noRecordsFound,
                      style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                    ),
                  );
                }

                return ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: state.displayedDevices.length + (state.isLoadingMore ? 1 : 0),
                  separatorBuilder: (_, _) => const SizedBox(height: 8),
                  itemBuilder: (context, index) {
                    if (index == state.displayedDevices.length) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Center(child: CustomDualRingLoader(size: 36)),
                      );
                    }

                    final device = state.displayedDevices[index];
                    final isChecked = state.selectedDeviceIds.contains(device.id);
                    final isSelectionMode = state.selectedDeviceIds.isNotEmpty;

                    return Dismissible(
                      key: ValueKey('device_${device.id}_${device.serialNumber}'),
                      direction: isSelectionMode
                          ? DismissDirection.none
                          : DismissDirection.endToStart,
                      confirmDismiss: (_) => _confirmSwipeDelete(context, device),
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEF4444),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.delete_outline_rounded, color: Colors.white, size: 20),
                            SizedBox(width: 6),
                            Text(
                              DeviceConstants.deleteBtn,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      child: _AnimatedDeviceCard(
                        device: device,
                        state: state,
                        isChecked: isChecked,
                        isSelectionMode: isSelectionMode,
                        index: index,
                        onEdit: () => _showAddEditDeviceDialog(context, state, device: device),
                        onSwap: () => _showSwapDeviceDialog(context, device),
                        onToggleBlock: (val) => _showBlockConfirmationDialog(context, device, val),
                      ),
                    );
                  },
                );
              }
              return const SizedBox.shrink();
            },
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }
}

// Top-Level Add / Edit Device Dialog Widget
class _AddEditDeviceDialogContent extends StatefulWidget {
  final BuildContext parentContext;
  final DeviceManagementLoaded initialState;
  final DeviceItemModel? device;

  const _AddEditDeviceDialogContent({
    required this.parentContext,
    required this.initialState,
    this.device,
  });

  @override
  State<_AddEditDeviceDialogContent> createState() => _AddEditDeviceDialogContentState();
}

class _AddEditDeviceDialogContentState extends State<_AddEditDeviceDialogContent> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _serialCtrl;
  late final TextEditingController _terminalCtrl;

  MerchantItemModel? _selectedMerchant;
  StoreItemModel? _selectedStore;
  ModelItemModel? _selectedModel;
  List<String> _selectedAcquirerIds = [];
  List<StoreItemModel> _merchantStores = [];
  bool _isLoadingStores = false;
  bool _isSubmitting = false;
  String? _submitError;

  @override
  void initState() {
    super.initState();
    final device = widget.device;
    _serialCtrl = TextEditingController(text: device?.serialNumber ?? '');
    _terminalCtrl = TextEditingController(text: device?.terminalId ?? '');
    _selectedAcquirerIds = List<String>.from(device?.acquirerIds ?? []);

    if (device != null) {
      final state = widget.initialState;
      final mMatches = state.merchants.where(
        (m) => m.id == device.merchantId || m.name == device.merchantName,
      );
      if (mMatches.isNotEmpty) _selectedMerchant = mMatches.first;

      final mdMatches = state.models.where(
        (m) => m.id == device.modelId || m.name == device.modelName,
      );
      if (mdMatches.isNotEmpty) _selectedModel = mdMatches.first;

      if (device.storeId.isNotEmpty || device.storeName.isNotEmpty) {
        _selectedStore = StoreItemModel(
          id: device.storeId,
          name: device.storeName,
          merchantId: device.merchantId,
          merchantName: device.merchantName,
        );
      }

      if (_selectedMerchant != null) {
        _loadStoresForMerchant(
          _selectedMerchant!.id,
          preselectDevice: device,
        );
      }
    }
  }

  Future<void> _loadStoresForMerchant(
    String merchantId, {
    DeviceItemModel? preselectDevice,
  }) async {
    setState(() => _isLoadingStores = true);
    final stores = await widget.parentContext
        .read<DeviceManagementCubit>()
        .fetchStoresForMerchant(merchantId);
    if (!mounted || _selectedMerchant?.id != merchantId) return;

    StoreItemModel? matchedStore;
    final targetId = preselectDevice?.storeId ?? _selectedStore?.id ?? '';
    final targetName =
        (preselectDevice?.storeName ?? _selectedStore?.name ?? '')
            .trim()
            .toLowerCase();

    for (final store in stores) {
      if (targetId.isNotEmpty && store.id == targetId) {
        matchedStore = store;
        break;
      }
    }
    if (matchedStore == null && targetName.isNotEmpty) {
      for (final store in stores) {
        if (store.name.trim().toLowerCase() == targetName) {
          matchedStore = store;
          break;
        }
      }
    }

    setState(() {
      _merchantStores = stores;
      if (preselectDevice != null) {
        _selectedStore = matchedStore ?? _selectedStore;
      } else if (_selectedStore != null && matchedStore != null) {
        _selectedStore = matchedStore;
      }
      _isLoadingStores = false;
    });
  }

  AcquirerItemModel? get _selectedAcquirer {
    if (_selectedAcquirerIds.isEmpty) return null;
    final targetId = _selectedAcquirerIds.first;
    for (final acq in widget.initialState.acquirers) {
      if (acq.id == targetId) return acq;
    }
    return null;
  }

  @override
  void dispose() {
    _serialCtrl.dispose();
    _terminalCtrl.dispose();
    super.dispose();
  }

  void _dismissKeyboardAndPop() {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop();
  }

  InputDecoration _dialogInputDecoration(String label, {IconData? prefixIcon, String? hintText}) {
    return InputDecoration(
      labelText: label,
      hintText: hintText,
      isDense: true,
      prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 18, color: const Color(0xFF64748B)) : null,
      labelStyle: const TextStyle(color: Color(0xFF64748B), fontSize: 12, fontWeight: FontWeight.w500),
      hintStyle: const TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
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
        borderSide: const BorderSide(color: AppTheme.primaryBlue, width: 1.5),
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
    final isEdit = widget.device != null;
    final cubit = widget.parentContext.read<DeviceManagementCubit>();

    return _DeviceBottomSheetFrame(
      icon: Icons.point_of_sale_rounded,
      title: isEdit ? DeviceConstants.editModalTitle : DeviceConstants.addModalTitle,
      subtitle: DeviceConstants.modalSubtitle,
      maxHeightFactor: 0.88,
      onClose: _isSubmitting ? null : _dismissKeyboardAndPop,
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.disabled,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

                    // Row 1: Serial Number & Terminal ID
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _serialCtrl,
                            autovalidateMode: AutovalidateMode.onUserInteraction,
                            decoration: _dialogInputDecoration(
                              DeviceConstants.serialNumberLabel,
                              prefixIcon: Icons.qr_code_scanner_rounded,
                              hintText: DeviceConstants.hintSerialNumber,
                            ),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Serial number is required';
                              }
                              if (val.trim().length < 3) {
                                return 'Min 3 characters';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: TextFormField(
                            controller: _terminalCtrl,
                            maxLength: 8,
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            autovalidateMode: AutovalidateMode.onUserInteraction,
                            decoration: _dialogInputDecoration(
                              DeviceConstants.terminalIdLabel,
                              prefixIcon: Icons.pin_rounded,
                              hintText: DeviceConstants.hintTerminalId,
                            ).copyWith(counterText: ''),
                            validator: (val) {
                              if (val == null || val.trim().isEmpty) {
                                return 'Terminal ID required';
                              }
                              if (val.trim().length != 8) {
                                return 'Must be 8 digits';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),

                    // Acquirer Bottom Sheet Picker
                    _PickerBottomSheetField<AcquirerItemModel>(
                      label: DeviceConstants.acquirerLabel,
                      prefixIcon: Icons.account_balance_outlined,
                      sheetTitle: DeviceConstants.selectAcquirerTitle,
                      value: _selectedAcquirer,
                      items: widget.initialState.acquirers,
                      labelBuilder: (acq) =>
                          acq.ppName.isNotEmpty ? acq.ppName : acq.id,
                      isSameItem: (a, b) => a.id == b.id,
                      onSelected: (acq) {
                        setState(() => _selectedAcquirerIds = [acq.id]);
                      },
                    ),
                    const SizedBox(height: 12),

                    // Merchant Bottom Sheet Picker
                    _PickerBottomSheetField<MerchantItemModel>(
                      label: DeviceConstants.merchantLabel,
                      prefixIcon: Icons.storefront_outlined,
                      sheetTitle: DeviceConstants.selectMerchantTitle,
                      value: _selectedMerchant,
                      items: widget.initialState.merchants,
                      labelBuilder: (m) => m.name,
                      subtitleBuilder: (m) =>
                          m.merchantGivenId.isNotEmpty ? m.merchantGivenId : null,
                      isSameItem: (a, b) => a.id == b.id,
                      validator: (val) => val == null ? 'Merchant required' : null,
                      onSelected: (m) {
                        setState(() {
                          _selectedMerchant = m;
                          _selectedStore = null;
                          _merchantStores = [];
                        });
                        _loadStoresForMerchant(m.id);
                      },
                    ),
                    const SizedBox(height: 12),

                    // Store Bottom Sheet Picker
                    _PickerBottomSheetField<StoreItemModel>(
                      label: DeviceConstants.storeLabel,
                      prefixIcon: Icons.store_rounded,
                      sheetTitle: DeviceConstants.selectStoreTitle,
                      value: _selectedStore,
                      items: _merchantStores,
                      isLoading: _isLoadingStores,
                      enabled: _selectedMerchant != null,
                      hintText: _selectedMerchant == null
                          ? DeviceConstants.selectMerchantFirstHint
                          : (_isLoadingStores
                              ? DeviceConstants.loadingStoresHint
                              : null),
                      labelBuilder: (st) => st.name,
                      subtitleBuilder: (st) =>
                          st.locality.isNotEmpty ? st.locality : null,
                      isSameItem: (a, b) => a.id == b.id,
                      validator: (val) => val == null ? 'Store required' : null,
                      onSelected: (st) {
                        setState(() => _selectedStore = st);
                      },
                    ),
                    const SizedBox(height: 12),

                    // Device Model Bottom Sheet Picker
                    _PickerBottomSheetField<ModelItemModel>(
                      label: DeviceConstants.deviceModelLabel,
                      prefixIcon: Icons.devices_other_rounded,
                      sheetTitle: DeviceConstants.selectModelTitle,
                      value: _selectedModel,
                      items: widget.initialState.models,
                      labelBuilder: (md) => md.name,
                      subtitleBuilder: (md) => md.oem.isNotEmpty ? md.oem : null,
                      isSameItem: (a, b) => a.id == b.id,
                      validator: (val) => val == null ? 'Model required' : null,
                      onSelected: (md) {
                        setState(() => _selectedModel = md);
                      },
                    ),
                    if (_submitError != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: const Color(0xFFFCA5A5)),
                        ),
                        child: Text(
                          _submitError!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF991B1B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                    const SizedBox(height: 20),

                    // Action Buttons (Cancel & Submit)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: _isSubmitting ? null : _dismissKeyboardAndPop,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF475569),
                            side: const BorderSide(color: Color(0xFFCBD5E1)),
                            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                          child: const Text(
                            DeviceConstants.cancelBtn,
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                        const SizedBox(width: 10),
                        ElevatedButton(
                          onPressed: _isSubmitting
                              ? null
                              : () async {
                                  if (!_formKey.currentState!.validate()) return;
                                  setState(() {
                                    _isSubmitting = true;
                                    _submitError = null;
                                  });

                                  final messenger = ScaffoldMessenger.of(widget.parentContext);
                                  final payload = {
                                    'serialNumber': _serialCtrl.text.trim(),
                                    'storeId': _selectedStore!.id,
                                    'storeName': _selectedStore!.name,
                                    'modelName': _selectedModel?.name ?? (widget.device?.modelName ?? ''),
                                    'modelId': _selectedModel?.id ?? (widget.device?.modelId ?? ''),
                                    'acquirerIds': _selectedAcquirerIds.isNotEmpty
                                        ? _selectedAcquirerIds
                                        : (widget.device?.acquirerIds ?? []),
                                    'terminalId': _terminalCtrl.text.trim(),
                                    'merchantName': _selectedMerchant!.name,
                                    'merchantId': _selectedMerchant!.id,
                                    'status': (widget.device?.status.isNotEmpty ?? false)
                                        ? widget.device!.status
                                        : 'ACTIVE',
                                  };

                                  final result = isEdit
                                      ? await cubit.updateDeviceDetails(widget.device!.id, payload)
                                      : await cubit.createDevice(payload);

                                  if (!mounted) return;
                                  if (result.success) {
                                    _dismissKeyboardAndPop();
                                    messenger.showSnackBar(
                                      SnackBar(
                                        content: Row(
                                          children: [
                                            const Icon(
                                              Icons.check_circle_rounded,
                                              color: Colors.white,
                                              size: 20,
                                            ),
                                            const SizedBox(width: 10),
                                            Expanded(
                                              child: Text(
                                                result.message.isNotEmpty
                                                    ? result.message
                                                    : (isEdit
                                                        ? DeviceConstants.deviceUpdatedSuccess
                                                        : DeviceConstants.deviceCreatedSuccess),
                                                style: const TextStyle(fontWeight: FontWeight.w600),
                                              ),
                                            ),
                                          ],
                                        ),
                                        backgroundColor: const Color(0xFF10B981),
                                        behavior: SnackBarBehavior.floating,
                                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      ),
                                    );
                                  } else {
                                    setState(() {
                                      _isSubmitting = false;
                                      _submitError = result.message.isNotEmpty
                                          ? result.message
                                          : DeviceConstants.deviceSaveFailed;
                                    });
                                  }
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.primaryBlue,
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
          child: _isSubmitting
              ? const CustomDualRingLoader(size: 20, onDarkBackground: true)
              : Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(isEdit ? Icons.save_rounded : Icons.add_rounded, size: 17),
                    const SizedBox(width: 6),
                    const Text(
                      DeviceConstants.submitBtn,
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
    );
  }
}

class _PickerBottomSheetField<T> extends StatelessWidget {
  final String label;
  final IconData prefixIcon;
  final String sheetTitle;
  final T? value;
  final List<T> items;
  final String Function(T item) labelBuilder;
  final String? Function(T item)? subtitleBuilder;
  final bool Function(T a, T b)? isSameItem;
  final String? hintText;
  final bool isLoading;
  final bool enabled;
  final FormFieldValidator<T>? validator;
  final ValueChanged<T> onSelected;

  const _PickerBottomSheetField({
    required this.label,
    required this.prefixIcon,
    required this.sheetTitle,
    required this.value,
    required this.items,
    required this.labelBuilder,
    required this.onSelected,
    this.subtitleBuilder,
    this.isSameItem,
    this.hintText,
    this.isLoading = false,
    this.enabled = true,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    final displayText = value != null ? labelBuilder(value as T) : '';

    return FormField<T>(
      validator: (_) => validator?.call(value),
      builder: (field) {
        return InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: (!enabled || isLoading)
              ? null
              : () async {
                  FocusManager.instance.primaryFocus?.unfocus();
                  final picked = await showModalBottomSheet<T>(
                    context: context,
                    isScrollControlled: true,
                    useSafeArea: true,
                    backgroundColor: Colors.transparent,
                    sheetAnimationStyle: const AnimationStyle(
                      duration: Duration(milliseconds: 300),
                      reverseDuration: Duration(milliseconds: 220),
                      curve: Curves.easeOutCubic,
                    ),
                    builder: (_) => _OptionPickerBottomSheet<T>(
                      title: sheetTitle,
                      icon: prefixIcon,
                      items: items,
                      selectedItem: value,
                      labelBuilder: labelBuilder,
                      subtitleBuilder: subtitleBuilder,
                      isSameItem: isSameItem,
                    ),
                  );
                  if (picked != null) {
                    field.didChange(picked);
                    onSelected(picked);
                  }
                },
          child: InputDecorator(
            isEmpty: displayText.isEmpty && (hintText == null || hintText!.isEmpty),
            decoration: InputDecoration(
              labelText: label,
              isDense: true,
              errorText: field.errorText,
              prefixIcon: Icon(
                prefixIcon,
                size: 18,
                color: enabled ? const Color(0xFF64748B) : const Color(0xFF94A3B8),
              ),
              suffixIcon: isLoading
                  ? const Padding(
                      padding: EdgeInsets.all(10),
                      child: CustomDualRingLoader(size: 20),
                    )
                  : Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: enabled
                          ? const Color(0xFF64748B)
                          : const Color(0xFFCBD5E1),
                    ),
              labelStyle: const TextStyle(
                color: Color(0xFF64748B),
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
              filled: true,
              fillColor: enabled ? Colors.white : const Color(0xFFF1F5F9),
              contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              errorBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(color: Color(0xFFEF4444)),
              ),
            ),
            child: Text(
              displayText.isNotEmpty ? displayText : (hintText ?? ''),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                color: displayText.isNotEmpty
                    ? const Color(0xFF0F172A)
                    : const Color(0xFF94A3B8),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OptionPickerBottomSheet<T> extends StatefulWidget {
  final String title;
  final IconData icon;
  final List<T> items;
  final T? selectedItem;
  final String Function(T item) labelBuilder;
  final String? Function(T item)? subtitleBuilder;
  final bool Function(T a, T b)? isSameItem;

  const _OptionPickerBottomSheet({
    required this.title,
    required this.icon,
    required this.items,
    required this.selectedItem,
    required this.labelBuilder,
    this.subtitleBuilder,
    this.isSameItem,
  });

  @override
  State<_OptionPickerBottomSheet<T>> createState() =>
      _OptionPickerBottomSheetState<T>();
}

class _OptionPickerBottomSheetState<T> extends State<_OptionPickerBottomSheet<T>> {
  final TextEditingController _searchCtrl = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  bool _isSelected(T item) {
    final current = widget.selectedItem;
    if (current == null) return false;
    return widget.isSameItem?.call(item, current) ?? (item == current);
  }

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxSheetHeight = MediaQuery.sizeOf(context).height * 0.72;
    final q = _query.trim().toLowerCase();
    final filtered = q.isEmpty
        ? widget.items
        : widget.items.where((item) {
            final label = widget.labelBuilder(item).toLowerCase();
            final sub = widget.subtitleBuilder?.call(item)?.toLowerCase() ?? '';
            return label.contains(q) || sub.contains(q);
          }).toList();

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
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
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(widget.icon, color: AppTheme.primaryBlue, size: 18),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        widget.title,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      icon: const Icon(Icons.close, size: 20, color: Color(0xFF64748B)),
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  ],
                ),
              ),
              if (widget.items.length > 5)
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
                  child: TextField(
                    controller: _searchCtrl,
                    onChanged: (val) => setState(() => _query = val),
                    decoration: InputDecoration(
                      hintText: DeviceConstants.searchOptionsHint,
                      hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
                      prefixIcon: const Icon(Icons.search_rounded, size: 18, color: Color(0xFF64748B)),
                      filled: true,
                      fillColor: Colors.white,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      enabledBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
                      ),
                      focusedBorder: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                        borderSide: const BorderSide(color: AppTheme.primaryBlue),
                      ),
                    ),
                  ),
                ),
              const Divider(color: Color(0xFFE2E8F0), height: 1),
              if (filtered.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 28, horizontal: 18),
                  child: Text(
                    DeviceConstants.noOptionsFound,
                    style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                  ),
                )
              else
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                    itemCount: filtered.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 6),
                    itemBuilder: (context, index) {
                      final item = filtered[index];
                      final selected = _isSelected(item);
                      final subtitle = widget.subtitleBuilder?.call(item);

                      return Material(
                        color: selected ? const Color(0xFFEFF6FF) : Colors.white,
                        borderRadius: BorderRadius.circular(12),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(12),
                          onTap: () => Navigator.of(context).pop(item),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: selected
                                    ? AppTheme.primaryBlue
                                    : const Color(0xFFE2E8F0),
                              ),
                            ),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        widget.labelBuilder(item),
                                        style: TextStyle(
                                          fontSize: 13.5,
                                          fontWeight: selected
                                              ? FontWeight.w700
                                              : FontWeight.w600,
                                          color: selected
                                              ? AppTheme.primaryBlue
                                              : const Color(0xFF0F172A),
                                        ),
                                      ),
                                      if (subtitle != null && subtitle.isNotEmpty) ...[
                                        const SizedBox(height: 2),
                                        Text(
                                          subtitle,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: Color(0xFF64748B),
                                          ),
                                        ),
                                      ],
                                    ],
                                  ),
                                ),
                                if (selected)
                                  const Icon(
                                    Icons.check_circle_rounded,
                                    color: AppTheme.primaryBlue,
                                    size: 20,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// Top-Level Animated Device Card Widget with EXPLICIT INLINE Actions (No Dropdown)
class _AnimatedDeviceCard extends StatefulWidget {
  final DeviceItemModel device;
  final DeviceManagementLoaded state;
  final bool isChecked;
  final bool isSelectionMode;
  final int index;
  final VoidCallback onEdit;
  final VoidCallback onSwap;
  final ValueChanged<bool> onToggleBlock;

  const _AnimatedDeviceCard({
    required this.device,
    required this.state,
    required this.isChecked,
    required this.isSelectionMode,
    required this.index,
    required this.onEdit,
    required this.onSwap,
    required this.onToggleBlock,
  });

  @override
  State<_AnimatedDeviceCard> createState() => _AnimatedDeviceCardState();
}

class _AnimatedDeviceCardState extends State<_AnimatedDeviceCard> with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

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
    final isChecked = widget.isChecked;
    final isSelectionMode = widget.isSelectionMode;
    final visibleCols = state.visibleColumns;

    final showSerial = visibleCols.contains('Serial Number');
    final showModel = visibleCols.contains('Model');
    final showTerminal = visibleCols.contains('Terminal ID');
    final showStatus = visibleCols.contains('Status');
    final showCreatedDate = visibleCols.contains('Created Date');
    final showBlockStatus = visibleCols.contains('Block Status');

    final metaItems = <_DeviceMetaItem>[
      if (showTerminal && device.terminalId.isNotEmpty)
        _DeviceMetaItem(
          icon: Icons.tag_rounded,
          label: DeviceConstants.tidShortLabel,
          value: device.terminalId,
        ),
      if (showModel && device.modelName.isNotEmpty)
        _DeviceMetaItem(
          icon: Icons.devices_other_rounded,
          label: DeviceConstants.modelShortLabel,
          value: device.modelName,
        ),
      if (device.merchantName.isNotEmpty)
        _DeviceMetaItem(
          icon: Icons.storefront_outlined,
          label: DeviceConstants.merchantShortLabel,
          value: device.merchantName,
        ),
    ];

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Container(
          decoration: BoxDecoration(
            color: isChecked ? const Color(0xFFF0F7FF) : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: isChecked ? AppTheme.primaryBlue : const Color(0xFFE2E8F0),
              width: isChecked ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                onLongPress: () {
                  HapticFeedback.selectionClick();
                  context
                      .read<DeviceManagementCubit>()
                      .toggleDeviceSelection(device.id);
                },
                onTap: () {
                  if (isSelectionMode) {
                    context
                        .read<DeviceManagementCubit>()
                        .toggleDeviceSelection(device.id);
                  } else {
                    Navigator.of(context).pushNamed(
                      AppRoutes.deviceDetail,
                      arguments: device,
                    );
                  }
                },
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          if (isSelectionMode) ...[
                            Icon(
                              isChecked
                                  ? Icons.check_circle_rounded
                                  : Icons.radio_button_unchecked_rounded,
                              size: 20,
                              color: isChecked
                                  ? AppTheme.primaryBlue
                                  : const Color(0xFF94A3B8),
                            ),
                            const SizedBox(width: 8),
                          ],
                          _DeviceLogoThumbnail(
                            modelLogoUrl: _resolveDeviceModelLogoUrl(
                              device,
                              state,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                if (showSerial) ...[
                                  const Text(
                                    DeviceConstants.serialTitle,
                                    style: TextStyle(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.5,
                                      color: Color(0xFF94A3B8),
                                    ),
                                  ),
                                  const SizedBox(height: 1),
                                  Text(
                                    device.serialNumber.isNotEmpty
                                        ? device.serialNumber
                                        : '-',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 14.5,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF0F172A),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          if (showStatus)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 7,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: device.isBlocked
                                        ? const Color(0xFFFEF2F2)
                                        : const Color(0xFFF0FDF4),
                                    border: Border.all(
                                      color: device.isBlocked
                                          ? const Color(0xFFFECACA)
                                          : const Color(0xFFBBF7D0),
                                    ),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 5,
                                        height: 5,
                                        decoration: BoxDecoration(
                                          color: device.isBlocked
                                              ? const Color(0xFFEF4444)
                                              : const Color(0xFF16A34A),
                                          shape: BoxShape.circle,
                                        ),
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        device.status,
                                        style: TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w700,
                                          color: device.isBlocked
                                              ? const Color(0xFFB91C1C)
                                              : const Color(0xFF15803D),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                if (showBlockStatus) ...[
                                  const SizedBox(height: 2),
                                  SizedBox(
                                    height: 24,
                                    child: Transform.scale(
                                      scale: 0.68,
                                      alignment: Alignment.centerRight,
                                      child: Switch(
                                        value: device.isBlocked,
                                        activeTrackColor: const Color(0xFFEF4444),
                                        onChanged: widget.onToggleBlock,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                        ],
                      ),
                      if (metaItems.isNotEmpty) ...[
                        const SizedBox(height: 8),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            children: [
                              for (int i = 0; i < metaItems.length; i++) ...[
                                if (i > 0)
                                  Container(
                                    width: 1,
                                    height: 22,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                    color: const Color(0xFFE2E8F0),
                                  ),
                                Expanded(
                                  child: _DeviceMetaCell(item: metaItems[i]),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                      const Divider(color: Color(0xFFF1F5F9), height: 14),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          if (showCreatedDate)
                            Row(
                              children: [
                                const Icon(
                                  Icons.calendar_today_outlined,
                                  size: 12,
                                  color: Color(0xFF94A3B8),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  device.formattedCreatedDate.replaceAll('\n', ' '),
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Color(0xFF64748B),
                                  ),
                                ),
                              ],
                            )
                          else
                            const SizedBox.shrink(),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              _DeviceCardActionChip(
                                icon: Icons.edit_note_rounded,
                                label: DeviceConstants.editLabel,
                                color: const Color(0xFF334155),
                                backgroundColor: const Color(0xFFF8FAFC),
                                borderColor: const Color(0xFFE2E8F0),
                                onTap: widget.onEdit,
                              ),
                              const SizedBox(width: 6),
                              _DeviceCardActionChip(
                                icon: Icons.swap_horiz_rounded,
                                label: DeviceConstants.swapLabel,
                                color: const Color(0xFF334155),
                                backgroundColor: const Color(0xFFF8FAFC),
                                borderColor: const Color(0xFFE2E8F0),
                                onTap: widget.onSwap,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DeviceBottomSheetFrame extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final double maxHeightFactor;
  final VoidCallback? onClose;
  final Widget child;

  const _DeviceBottomSheetFrame({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.child,
    this.maxHeightFactor = 0.85,
    this.onClose,
  });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxSheetHeight = MediaQuery.sizeOf(context).height * maxHeightFactor;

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
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(18, 10, 18, 18),
                physics: const BouncingScrollPhysics(),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        width: 40,
                        height: 4,
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: const Color(0xFFCBD5E1),
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.primaryBlue.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(icon, color: AppTheme.primaryBlue, size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.3,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                subtitle,
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF64748B),
                                  height: 1.3,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          padding: EdgeInsets.zero,
                          constraints: const BoxConstraints(),
                          onPressed: onClose,
                          icon: Container(
                            padding: const EdgeInsets.all(5),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.close,
                              size: 18,
                              color: Color(0xFF64748B),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Divider(color: Color(0xFFE2E8F0), height: 1),
                    const SizedBox(height: 14),
                    child,
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _SwapDeviceSheetContent extends StatefulWidget {
  final BuildContext parentContext;
  final DeviceItemModel device;

  const _SwapDeviceSheetContent({
    required this.parentContext,
    required this.device,
  });

  @override
  State<_SwapDeviceSheetContent> createState() => _SwapDeviceSheetContentState();
}

class _SwapDeviceSheetContentState extends State<_SwapDeviceSheetContent> {
  late final TextEditingController _serialCtrl;
  late final TextEditingController _terminalCtrl;
  String? _validationError;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _serialCtrl = TextEditingController(text: widget.device.serialNumber);
    _terminalCtrl = TextEditingController(text: widget.device.terminalId);
  }

  @override
  void dispose() {
    _serialCtrl.dispose();
    _terminalCtrl.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration({
    required String labelText,
    required IconData prefixIcon,
  }) {
    return InputDecoration(
      labelText: labelText,
      labelStyle: const TextStyle(fontSize: 13, color: Color(0xFF475569)),
      prefixIcon: Icon(prefixIcon, size: 18, color: const Color(0xFF64748B)),
      filled: true,
      fillColor: Colors.white,
      isDense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: AppTheme.primaryBlue, width: 1.5),
      ),
    );
  }

  Future<void> _submit() async {
    final newSerial = _serialCtrl.text.trim();
    final newTerminal = _terminalCtrl.text.trim();

    if (newSerial.isEmpty || newTerminal.isEmpty) {
      setState(() => _validationError = DeviceConstants.swapEmptyFieldsError);
      return;
    }

    if (newTerminal.length != 8) {
      setState(
        () => _validationError = DeviceConstants.swapTerminalLengthError,
      );
      return;
    }

    if (newSerial == widget.device.serialNumber &&
        newTerminal == widget.device.terminalId) {
      setState(
        () => _validationError = DeviceConstants.swapDeviceValidationText,
      );
      return;
    }

    final messenger = ScaffoldMessenger.of(widget.parentContext);
    final navigator = Navigator.of(context);
    final cubit = widget.parentContext.read<DeviceManagementCubit>();

    setState(() {
      _validationError = null;
      _isSubmitting = true;
    });

    final response = await cubit.swapDevice(
      widget.device.id,
      newSerial,
      newTerminal,
    );

    if (!mounted) return;

    if (response.isSuccess) {
      navigator.pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            response.message.isNotEmpty
                ? response.message
                : DeviceConstants.swapSuccessDefault,
          ),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
        ),
      );
    } else {
      setState(() {
        _isSubmitting = false;
        _validationError = response.message.isNotEmpty
            ? response.message
            : DeviceConstants.swapFailedDefault;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return _DeviceBottomSheetFrame(
      icon: Icons.swap_horizontal_circle_rounded,
      title: DeviceConstants.swapModalTitle,
      subtitle: DeviceConstants.swapModalSubtitle,
      onClose: _isSubmitting ? null : () => Navigator.of(context).pop(),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextField(
            controller: _serialCtrl,
            decoration: _inputDecoration(
              labelText: DeviceConstants.serialNumberLabel,
              prefixIcon: Icons.qr_code_scanner_rounded,
            ),
          ),
          const SizedBox(height: 12),
          TextField(
            controller: _terminalCtrl,
            maxLength: 8,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            decoration: _inputDecoration(
              labelText: DeviceConstants.terminalIdLabel,
              prefixIcon: Icons.pin_rounded,
            ).copyWith(counterText: ''),
          ),
          if (_validationError != null) ...[
            const SizedBox(height: 12),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFFCA5A5)),
              ),
              child: Text(
                _validationError!,
                style: const TextStyle(
                  fontSize: 12,
                  color: Color(0xFF991B1B),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: _isSubmitting ? null : () => Navigator.of(context).pop(),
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
                  DeviceConstants.cancelBtn,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppTheme.primaryBlue,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 11,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                child: _isSubmitting
                    ? const CustomDualRingLoader(size: 20, onDarkBackground: true)
                    : const Text(
                        DeviceConstants.submitBtn,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DeviceCompactActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool outlined;
  final Color accentColor;
  final Color? borderColor;
  final VoidCallback? onTap;

  const _DeviceCompactActionButton({
    required this.icon,
    required this.label,
    required this.outlined,
    required this.accentColor,
    this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final fg = outlined ? accentColor : Colors.white;
    return Material(
      color: outlined ? Colors.white : accentColor,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: outlined
                ? Border.all(color: borderColor ?? accentColor)
                : null,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: 15, color: fg),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: fg,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DeviceMetaItem {
  final IconData icon;
  final String label;
  final String value;

  const _DeviceMetaItem({
    required this.icon,
    required this.label,
    required this.value,
  });
}

class _DeviceMetaCell extends StatelessWidget {
  final _DeviceMetaItem item;

  const _DeviceMetaCell({required this.item});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Icon(item.icon, size: 11, color: const Color(0xFF94A3B8)),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                item.label.toUpperCase(),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.4,
                  color: Color(0xFF94A3B8),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Text(
          item.value,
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

class _DeviceCardActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final Color backgroundColor;
  final Color borderColor;
  final VoidCallback onTap;

  const _DeviceCardActionChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.backgroundColor,
    required this.borderColor,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 4),
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: BorderRadius.circular(6),
          border: Border.all(color: borderColor),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 13, color: color),
            const SizedBox(width: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.w700,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

String _resolveDeviceModelLogoUrl(
  DeviceItemModel device,
  DeviceManagementLoaded state,
) {
  final directUrl = device.modelLogoUrl.trim();
  if (directUrl.isNotEmpty) return directUrl;

  for (final model in state.models) {
    if (device.modelId.isNotEmpty && model.id == device.modelId) {
      return model.modelLogoUrl.trim();
    }
  }

  final targetName = device.modelName.trim().toLowerCase();
  if (targetName.isNotEmpty) {
    for (final model in state.models) {
      if (model.name.trim().toLowerCase() == targetName) {
        return model.modelLogoUrl.trim();
      }
    }
  }
  return '';
}

class _DeviceLogoThumbnail extends StatelessWidget {
  final String modelLogoUrl;

  const _DeviceLogoThumbnail({required this.modelLogoUrl});

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: 38,
      height: 38,
      decoration: BoxDecoration(
        color: const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: const Icon(
        Icons.point_of_sale_rounded,
        color: AppTheme.primaryBlue,
        size: 19,
      ),
    );

    return ModelLogoThumbnail(
      url: modelLogoUrl,
      size: 38,
      fallback: fallback,
    );
  }
}
