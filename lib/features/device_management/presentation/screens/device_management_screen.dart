import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/widgets/custom_loader.dart';
import '../../../../shared_widgets/main_layout.dart';
import '../../constants/device_constants.dart';
import '../../constants/device_detail_constants.dart';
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
    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        return _AddEditDeviceDialogContent(
          parentContext: parentContext,
          initialState: state,
          device: device,
        );
      },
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
    final serialCtrl = TextEditingController(text: device.serialNumber);
    final terminalCtrl = TextEditingController(text: device.terminalId);
    String? validationError;

    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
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
                                Icons.swap_horizontal_circle_rounded,
                                color: Color(0xFF2563EB),
                                size: 22,
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Text(
                              DeviceConstants.swapModalTitle,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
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
                    TextField(
                      controller: serialCtrl,
                      decoration: InputDecoration(
                        labelText: DeviceConstants.serialNumberLabel,
                        prefixIcon: const Icon(Icons.qr_code_scanner_rounded, size: 18, color: Color(0xFF64748B)),
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2563EB))),
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: terminalCtrl,
                      maxLength: 8,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        labelText: DeviceConstants.terminalIdLabel,
                        prefixIcon: const Icon(Icons.pin_rounded, size: 18, color: Color(0xFF64748B)),
                        counterText: '',
                        filled: true,
                        fillColor: Colors.white,
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFFE2E8F0))),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: const BorderSide(color: Color(0xFF2563EB))),
                      ),
                    ),
                    if (validationError != null) ...[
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
                          validationError!,
                          style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFF991B1B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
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
                          child: const Text(DeviceConstants.cancelBtn, style: TextStyle(fontWeight: FontWeight.w600)),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: () async {
                            final newSerial = serialCtrl.text.trim();
                            final newTerminal = terminalCtrl.text.trim();

                            if (newSerial.isEmpty || newTerminal.isEmpty) {
                              setModalState(() {
                                validationError = 'Serial Number and Terminal ID cannot be empty.';
                              });
                              return;
                            }

                            if (newTerminal.length != 8) {
                              setModalState(() {
                                validationError = 'Terminal ID must contain exactly 8 digits.';
                              });
                              return;
                            }

                            if (newSerial == device.serialNumber && newTerminal == device.terminalId) {
                              setModalState(() {
                                validationError = DeviceConstants.swapDeviceValidationText;
                              });
                              return;
                            }

                            final response = await parentContext
                                .read<DeviceManagementCubit>()
                                .swapDevice(device.id, newSerial, newTerminal);

                            if (dialogContext.mounted) {
                              if (response.isSuccess) {
                                Navigator.of(dialogContext).pop();
                                ScaffoldMessenger.of(parentContext).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      response.message.isNotEmpty
                                          ? response.message
                                          : 'Device swapped successfully',
                                    ),
                                    backgroundColor: const Color(0xFF10B981),
                                    behavior: SnackBarBehavior.floating,
                                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                  ),
                                );
                              } else {
                                setModalState(() {
                                  validationError = response.message.isNotEmpty
                                      ? response.message
                                      : 'Failed to swap device';
                                });
                              }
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
                          child: const Text(DeviceConstants.submitBtn, style: TextStyle(fontWeight: FontWeight.w700)),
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

  void _showVisibleColumnsDialog(BuildContext parentContext, DeviceManagementLoaded state) {
    final cubit = parentContext.read<DeviceManagementCubit>();

    showModalBottomSheet(
      context: parentContext,
      backgroundColor: Colors.white,
      isScrollControlled: true,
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

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: const [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DeviceConstants.pageTitle,
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      letterSpacing: -0.3,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(
                    DeviceConstants.breadcrumbText,
                    style: TextStyle(
                      fontSize: 13,
                      color: Color(0xFF64748B),
                      fontWeight: FontWeight.w500,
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
                      context.read<DeviceManagementCubit>().searchDevices(val);
                    },
                    decoration: const InputDecoration(
                      hintText: DeviceConstants.searchHint,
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
                BlocBuilder<DeviceManagementCubit, DeviceManagementState>(
                  builder: (context, state) {
                    return IconButton(
                      icon: const Icon(Icons.tune_rounded, size: 20, color: Color(0xFF2563EB)),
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
          const SizedBox(height: 16),

          // Top Action Buttons Grid
          BlocBuilder<DeviceManagementCubit, DeviceManagementState>(
            builder: (context, state) {
              final isLoaded = state is DeviceManagementLoaded;

              return Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: isLoaded
                              ? () {
                                  final selectedSerials = state.allDevices
                                      .where((d) => state.selectedDeviceIds.contains(d.id))
                                      .map((d) => d.serialNumber)
                                      .where((sn) => sn.isNotEmpty)
                                      .toList();
                                  if (selectedSerials.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(DeviceConstants.selectDeviceToDelete),
                                        backgroundColor: Colors.orangeAccent,
                                      ),
                                    );
                                    return;
                                  }
                                  _showDeleteConfirmationDialog(context, selectedSerials);
                                }
                              : null,
                          icon: const Icon(Icons.delete_outline_rounded, size: 18, color: Color(0xFFEF4444)),
                          label: const Text(
                            DeviceConstants.deleteBtn,
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFFEF4444)),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFFFECACA)),
                            backgroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: isLoaded
                              ? () {
                                  final selectedSerials = state.allDevices
                                      .where((d) => state.selectedDeviceIds.contains(d.id))
                                      .map((d) => d.serialNumber)
                                      .where((sn) => sn.isNotEmpty)
                                      .toList();
                                  if (selectedSerials.isEmpty) {
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(
                                        content: Text(DeviceConstants.selectDeviceToBlock),
                                        backgroundColor: Colors.orangeAccent,
                                      ),
                                    );
                                    return;
                                  }
                                  _showBulkBlockUnblockDialog(context, selectedSerials);
                                }
                              : null,
                          icon: const Icon(Icons.block_rounded, size: 18, color: Color(0xFF2563EB)),
                          label: const Text(
                            DeviceConstants.blockUnblockBtn,
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF2563EB)),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFF93C5FD)),
                            backgroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: () => _showUploadDevicesDialog(context),
                          icon: const Icon(Icons.cloud_upload_outlined, size: 18, color: Color(0xFF2563EB)),
                          label: const Text(
                            DeviceConstants.uploadBtn,
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF2563EB)),
                          ),
                          style: OutlinedButton.styleFrom(
                            side: const BorderSide(color: Color(0xFF2563EB)),
                            backgroundColor: Colors.white,
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: isLoaded
                              ? () => _showAddEditDeviceDialog(context, state)
                              : null,
                          icon: const Icon(Icons.add_circle_outline_rounded, size: 18, color: Colors.white),
                          label: const Text(
                            DeviceConstants.addBtn,
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            foregroundColor: Colors.white,
                            elevation: 3,
                            shadowColor: const Color(0xFF2563EB).withValues(alpha: 0.35),
                            padding: const EdgeInsets.symmetric(vertical: 14),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 20),

          // Device Cards List
          BlocBuilder<DeviceManagementCubit, DeviceManagementState>(
            builder: (context, state) {
              if (state is DeviceManagementLoading || state is DeviceManagementInitial) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 80),
                  child: CustomLoader(message: 'Loading devices...'),
                );
              } else if (state is DeviceManagementError) {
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
                    padding: const EdgeInsets.all(48),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: const Text(
                      'No device records found.',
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
                    final isChecked = state.selectedDeviceIds.contains(device.id);

                    return _AnimatedDeviceCard(
                      device: device,
                      state: state,
                      isChecked: isChecked,
                      index: index,
                      onEdit: () => _showAddEditDeviceDialog(context, state, device: device),
                      onSwap: () => _showSwapDeviceDialog(context, device),
                      onDelete: () => _showDeleteConfirmationDialog(context, [device.serialNumber]),
                      onToggleBlock: (val) => _showBlockConfirmationDialog(context, device, val),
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
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final device = widget.device;
    _serialCtrl = TextEditingController(text: device?.serialNumber ?? '');
    _terminalCtrl = TextEditingController(text: device?.terminalId ?? '');
    _selectedAcquirerIds = List<String>.from(device?.acquirerIds ?? []);

    if (widget.device != null) {
      final state = widget.initialState;
      final mMatches = state.merchants.where((m) => m.id == device!.merchantId || m.name == device.merchantName);
      if (mMatches.isNotEmpty) _selectedMerchant = mMatches.first;

      final mdMatches = state.models.where((m) => m.id == device!.modelId || m.name == device.modelName);
      if (mdMatches.isNotEmpty) _selectedModel = mdMatches.first;

      if (_selectedMerchant != null) {
        widget.parentContext.read<DeviceManagementCubit>().fetchStoresForMerchant(_selectedMerchant!.id);
      }
    }
  }

  @override
  void dispose() {
    _serialCtrl.dispose();
    _terminalCtrl.dispose();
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
    final isEdit = widget.device != null;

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
          constraints: const BoxConstraints(maxWidth: 580),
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
                  // Dialog Header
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
                              Icons.point_of_sale_rounded,
                              color: Color(0xFF2563EB),
                              size: 22,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isEdit ? DeviceConstants.editModalTitle : DeviceConstants.addModalTitle,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: -0.3,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                              const SizedBox(height: 2),
                              const Text(
                                'Configure POS terminal hardware and merchant mapping',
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

                  // Row 1: Serial Number & Terminal ID
                  Row(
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
                              return 'Must be at least 3 characters';
                            }
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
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
                              return 'Terminal ID is required';
                            }
                            if (val.trim().length != 8) {
                              return 'Must be exactly 8 digits';
                            }
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Row 2: Acquirer Dropdown
                  DropdownButtonFormField<String>(
                    initialValue: _selectedAcquirerIds.isNotEmpty ? _selectedAcquirerIds.first : null,
                    decoration: _dialogInputDecoration(
                      DeviceConstants.acquirerLabel,
                      prefixIcon: Icons.account_balance_outlined,
                    ),
                    items: widget.initialState.acquirers.map((acq) {
                      return DropdownMenuItem(
                        value: acq.id,
                        child: Text(acq.ppName.isNotEmpty ? acq.ppName : acq.id, style: const TextStyle(fontSize: 13)),
                      );
                    }).toList(),
                    onChanged: (val) {
                      if (val != null) {
                        setState(() => _selectedAcquirerIds = [val]);
                      }
                    },
                  ),
                  const SizedBox(height: 14),

                  // Row 3: Merchant & Store Dropdowns
                  Row(
                    children: [
                      Expanded(
                        child: DropdownButtonFormField<MerchantItemModel>(
                          initialValue: _selectedMerchant,
                          decoration: _dialogInputDecoration(
                            DeviceConstants.merchantLabel,
                            prefixIcon: Icons.storefront_outlined,
                          ),
                          items: widget.initialState.merchants.map((m) {
                            return DropdownMenuItem(
                              value: m,
                              child: Text(m.name, style: const TextStyle(fontSize: 13)),
                            );
                          }).toList(),
                          validator: (val) => val == null ? 'Merchant required' : null,
                          onChanged: (val) {
                            if (val != null) {
                              setState(() {
                                _selectedMerchant = val;
                                _selectedStore = null;
                              });
                              widget.parentContext.read<DeviceManagementCubit>().fetchStoresForMerchant(val.id);
                            }
                          },
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButtonFormField<StoreItemModel>(
                          initialValue: _selectedStore,
                          decoration: _dialogInputDecoration(
                            DeviceConstants.storeLabel,
                            prefixIcon: Icons.store_rounded,
                          ),
                          items: widget.initialState.merchantStores.map((st) {
                            return DropdownMenuItem(
                              value: st,
                              child: Text(st.name, style: const TextStyle(fontSize: 13)),
                            );
                          }).toList(),
                          validator: (val) => val == null ? 'Store required' : null,
                          onChanged: (val) {
                            setState(() => _selectedStore = val);
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Row 4: Device Model Dropdown
                  DropdownButtonFormField<ModelItemModel>(
                    initialValue: _selectedModel,
                    decoration: _dialogInputDecoration(
                      DeviceConstants.deviceModelLabel,
                      prefixIcon: Icons.devices_other_rounded,
                    ),
                    items: widget.initialState.models.map((md) {
                      return DropdownMenuItem(
                        value: md,
                        child: Text(md.name, style: const TextStyle(fontSize: 13)),
                      );
                    }).toList(),
                    validator: (val) => val == null ? 'Model required' : null,
                    onChanged: (val) {
                      setState(() => _selectedModel = val);
                    },
                  ),
                  const SizedBox(height: 24),

                  // Action Buttons (Cancel & Submit)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      OutlinedButton(
                        onPressed: _isSubmitting ? null : _dismissKeyboardAndPop,
                        style: OutlinedButton.styleFrom(
                          foregroundColor: const Color(0xFF475569),
                          side: const BorderSide(color: Color(0xFFCBD5E1)),
                          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          DeviceConstants.cancelBtn,
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                        ),
                      ),
                      const SizedBox(width: 12),
                      ElevatedButton(
                        onPressed: _isSubmitting
                            ? null
                            : () async {
                                if (!_formKey.currentState!.validate()) return;
                                setState(() => _isSubmitting = true);

                                final payload = {
                                  'serialNumber': _serialCtrl.text.trim(),
                                  'terminalId': _terminalCtrl.text.trim(),
                                  'merchantId': _selectedMerchant!.id,
                                  'merchantName': _selectedMerchant!.name,
                                  'storeId': _selectedStore!.id,
                                  'storeName': _selectedStore!.name,
                                  'modelId': _selectedModel?.id ?? (widget.device?.modelId ?? ''),
                                  'modelName': _selectedModel?.name ?? (widget.device?.modelName ?? ''),
                                  'acquirerIds': _selectedAcquirerIds.isNotEmpty
                                      ? _selectedAcquirerIds
                                      : (widget.device?.acquirerIds ?? []),
                                  'status': widget.device?.status ?? 'ACTIVE',
                                };

                                final cubit = widget.parentContext.read<DeviceManagementCubit>();
                                final success = isEdit
                                    ? await cubit.updateDeviceDetails(widget.device!.id, payload)
                                    : await cubit.createDevice(payload);

                                if (context.mounted) {
                                  _dismissKeyboardAndPop();
                                  ScaffoldMessenger.of(widget.parentContext).showSnackBar(
                                    SnackBar(
                                      content: Row(
                                        children: [
                                          Icon(
                                            success ? Icons.check_circle_rounded : Icons.error_outline_rounded,
                                            color: Colors.white,
                                            size: 20,
                                          ),
                                          const SizedBox(width: 10),
                                          Text(
                                            success
                                                ? (isEdit
                                                    ? 'Device details update successfully'
                                                    : 'Device is added Successfully')
                                                : 'Failed to save device',
                                            style: const TextStyle(fontWeight: FontWeight.w600),
                                          ),
                                        ],
                                      ),
                                      backgroundColor: success
                                          ? const Color(0xFF10B981)
                                          : const Color(0xFFEF4444),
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
                          shadowColor: const Color(0xFF2563EB).withValues(alpha: 0.3),
                          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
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
                                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                                ),
                              )
                            : Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(isEdit ? Icons.save_rounded : Icons.add_rounded, size: 18),
                                  const SizedBox(width: 6),
                                  Text(
                                    DeviceConstants.submitBtn,
                                    style: const TextStyle(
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

// Top-Level Animated Device Card Widget with EXPLICIT INLINE Actions (No Dropdown)
class _AnimatedDeviceCard extends StatefulWidget {
  final DeviceItemModel device;
  final DeviceManagementLoaded state;
  final bool isChecked;
  final int index;
  final VoidCallback onEdit;
  final VoidCallback onSwap;
  final VoidCallback onDelete;
  final ValueChanged<bool> onToggleBlock;

  const _AnimatedDeviceCard({
    required this.device,
    required this.state,
    required this.isChecked,
    required this.index,
    required this.onEdit,
    required this.onSwap,
    required this.onDelete,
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
    final visibleCols = state.visibleColumns;

    final showSerial = visibleCols.contains('Serial Number');
    final showModel = visibleCols.contains('Model');
    final showTerminal = visibleCols.contains('Terminal ID');
    final showStatus = visibleCols.contains('Status');
    final showCreatedDate = visibleCols.contains('Created Date');
    final showBlockStatus = visibleCols.contains('Block Status');

    return FadeTransition(
      opacity: _fadeAnimation,
      child: SlideTransition(
        position: _slideAnimation,
        child: Container(
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: isChecked
                  ? const Color(0xFF2563EB)
                  : const Color(0xFFD1D5DB),
              width: isChecked ? 1.5 : 1,
            ),
          ),
          child: Material(
            color: Colors.transparent,
            borderRadius: BorderRadius.circular(8),
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () {
                Navigator.of(context).pushNamed(
                  AppRoutes.deviceDetail,
                  arguments: device,
                );
              },
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // =========================================================
                    // TOP SECTION
                    // =========================================================
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // Checkbox
                        SizedBox(
                          width: 24,
                          height: 24,
                          child: Checkbox(
                            value: isChecked,
                            activeColor: const Color(0xFF374151),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(3),
                            ),
                            side: const BorderSide(
                              color: Color(0xFF9CA3AF),
                              width: 1.5,
                            ),
                            onChanged: (val) {
                              context
                                  .read<DeviceManagementCubit>()
                                  .toggleDeviceSelection(device.id);
                            },
                          ),
                        ),

                        const SizedBox(width: 10),

                        // Device Image
                        Image.network(
                          DeviceDetailConstants.deviceIconNetworkUrl,
                          height: 38,
                          width: 38,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              width: 38,
                              height: 38,
                              padding: const EdgeInsets.all(6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF3F4F6),
                                borderRadius: BorderRadius.circular(4),
                                border: Border.all(
                                  color: const Color(0xFFE5E7EB),
                                ),
                              ),
                              child: const Icon(
                                Icons.point_of_sale_outlined,
                                color: Color(0xFF4B5563),
                                size: 20,
                              ),
                            );
                          },
                        ),

                        const SizedBox(width: 12),

                        // =====================================================
                        // DEVICE INFORMATION
                        // =====================================================
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (showSerial)
                                Text(
                                  device.serialNumber.isNotEmpty
                                      ? device.serialNumber
                                      : '-',
                                  style: const TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w600,
                                    color: Color(0xFF1F2937),
                                  ),
                                ),

                              const SizedBox(height: 6),

                              Wrap(
                                spacing: 6,
                                runSpacing: 4,
                                children: [
                                  // Terminal ID
                                  if (showTerminal &&
                                      device.terminalId.isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF9FAFB),
                                        border: Border.all(
                                          color: const Color(0xFFD1D5DB),
                                        ),
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                      child: Text(
                                        'TID: ${device.terminalId}',
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF4B5563),
                                        ),
                                      ),
                                    ),

                                  // Model
                                  if (showModel &&
                                      device.modelName.isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF9FAFB),
                                        border: Border.all(
                                          color: const Color(0xFFD1D5DB),
                                        ),
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                      child: Text(
                                        device.modelName,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF4B5563),
                                        ),
                                      ),
                                    ),

                                  // Merchant
                                  if (device.merchantName.isNotEmpty)
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 7,
                                        vertical: 3,
                                      ),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFF9FAFB),
                                        border: Border.all(
                                          color: const Color(0xFFD1D5DB),
                                        ),
                                        borderRadius: BorderRadius.circular(3),
                                      ),
                                      child: Text(
                                        device.merchantName,
                                        style: const TextStyle(
                                          fontSize: 10,
                                          fontWeight: FontWeight.w500,
                                          color: Color(0xFF4B5563),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 12),

                        // =====================================================
                        // STATUS
                        // =====================================================
                        if (showStatus)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 9,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  border: Border.all(
                                    color: device.isBlocked
                                        ? const Color(0xFFE5B4B4)
                                        : const Color(0xFFA7C9B5),
                                  ),
                                  borderRadius: BorderRadius.circular(3),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 6,
                                      height: 6,
                                      decoration: BoxDecoration(
                                        color: device.isBlocked
                                            ? const Color(0xFFB91C1C)
                                            : const Color(0xFF15803D),
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 5),
                                    Text(
                                      device.status,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                        color: device.isBlocked
                                            ? const Color(0xFF991B1B)
                                            : const Color(0xFF166534),
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              if (showBlockStatus) ...[
                                const SizedBox(height: 6),
                                Transform.scale(
                                  scale: 0.75,
                                  child: Switch(
                                    value: device.isBlocked,
                                    activeTrackColor:
                                    const Color(0xFF6B7280),
                                    onChanged: widget.onToggleBlock,
                                  ),
                                ),
                              ],
                            ],
                          ),
                      ],
                    ),

                    const SizedBox(height: 14),

                    // =========================================================
                    // DIVIDER
                    // =========================================================
                    const Divider(
                      color: Color(0xFFE5E7EB),
                      height: 1,
                    ),

                    const SizedBox(height: 10),

                    // =========================================================
                    // BOTTOM SECTION
                    // =========================================================
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        // -----------------------------------------------------
                        // DATE & TIME
                        // -----------------------------------------------------
                        if (showCreatedDate)
                          Builder(
                            builder: (context) {
                              final dateParts =
                              device.formattedCreatedDate.split('\n');

                              final dateStr = dateParts.isNotEmpty
                                  ? dateParts.first
                                  : '';

                              final timeStr = dateParts.length > 1
                                  ? dateParts[1]
                                  : '';

                              return Column(
                                crossAxisAlignment:
                                CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    dateStr,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      fontWeight: FontWeight.w600,
                                      color: Color(0xFF374151),
                                    ),
                                  ),
                                  if (timeStr.isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      timeStr,
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: Color(0xFF6B7280),
                                      ),
                                    ),
                                  ],
                                ],
                              );
                            },
                          ),

                        // -----------------------------------------------------
                        // CLASSIC ACTION BAR
                        // -----------------------------------------------------
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            // EDIT
                            InkWell(
                              onTap: widget.onEdit,
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 5,
                                ),
                                child: Text(
                                  'Edit',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF374151),
                                  ),
                                ),
                              ),
                            ),

                            // Vertical Separator
                            Container(
                              height: 16,
                              width: 1,
                              color: const Color(0xFFD1D5DB),
                            ),

                            // SWAP
                            InkWell(
                              onTap: widget.onSwap,
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 5,
                                ),
                                child: Text(
                                  'Swap',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF374151),
                                  ),
                                ),
                              ),
                            ),

                            // Vertical Separator
                            Container(
                              height: 16,
                              width: 1,
                              color: const Color(0xFFD1D5DB),
                            ),

                            // DELETE
                            InkWell(
                              onTap: widget.onDelete,
                              child: const Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 5,
                                ),
                                child: Text(
                                  'Delete',
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                    color: Color(0xFF991B1B),
                                  ),
                                ),
                              ),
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
        // child: Container(
        //   margin: const EdgeInsets.only(bottom: 14),
        //   decoration: BoxDecoration(
        //     color: Colors.white,
        //     borderRadius: BorderRadius.circular(16),
        //     border: Border.all(
        //       color: isChecked ? const Color(0xFF2563EB) : const Color(0xFFE2E8F0),
        //       width: isChecked ? 1.5 : 1,
        //     ),
        //     boxShadow: [
        //       BoxShadow(
        //         color: isChecked
        //             ? const Color(0xFF2563EB).withValues(alpha: 0.08)
        //             : const Color(0xFF0F172A).withValues(alpha: 0.04),
        //         blurRadius: 16,
        //         offset: const Offset(0, 4),
        //       ),
        //     ],
        //   ),
        //   child: Material(
        //     color: Colors.transparent,
        //     borderRadius: BorderRadius.circular(16),
        //     child: InkWell(
        //       borderRadius: BorderRadius.circular(16),
        //       onTap: () {
        //         Navigator.of(context).pushNamed(
        //           AppRoutes.deviceDetail,
        //           arguments: device,
        //         );
        //       },
        //       child: Padding(
        //         padding: const EdgeInsets.all(18),
        //       child: Column(
        //         crossAxisAlignment: CrossAxisAlignment.start,
        //         children: [
        //           // Top Row: Comfortable Checkbox, Zyro Device Network Image, Serial Number, Badges & Status
        //           Row(
        //             crossAxisAlignment: CrossAxisAlignment.center,
        //             children: [
        //               // Comfortable Checkbox
        //               SizedBox(
        //                 width: 26,
        //                 height: 26,
        //                 child: Checkbox(
        //                   value: isChecked,
        //                   activeColor: const Color(0xFF2563EB),
        //                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        //                   side: const BorderSide(color: Color(0xFFCBD5E1), width: 1.5),
        //                   onChanged: (val) {
        //                     context.read<DeviceManagementCubit>().toggleDeviceSelection(device.id);
        //                   },
        //                 ),
        //               ),
        //               const SizedBox(width: 10),
        //
        //               // Zyro Device Network Image
        //               Image.network(
        //                 DeviceDetailConstants.deviceIconNetworkUrl,
        //                 height: 40,
        //                 fit: BoxFit.contain,
        //                 errorBuilder: (context, error, stackTrace) => Container(
        //                   padding: const EdgeInsets.all(6),
        //                   decoration: BoxDecoration(
        //                     color: const Color(0xFFEFF6FF),
        //                     borderRadius: BorderRadius.circular(8),
        //                   ),
        //                   child: const Icon(Icons.point_of_sale_rounded, color: Color(0xFF2563EB), size: 20),
        //                 ),
        //               ),
        //               const SizedBox(width: 12),
        //
        //               // Serial Number & Identifiers
        //               Expanded(
        //                 child: Column(
        //                   crossAxisAlignment: CrossAxisAlignment.start,
        //                   children: [
        //                     if (showSerial)
        //                       Text(
        //                         device.serialNumber.isNotEmpty ? device.serialNumber : '-',
        //                         style: const TextStyle(
        //                           fontSize: 16,
        //                           fontWeight: FontWeight.bold,
        //                           color: Color(0xFF0F172A),
        //                           letterSpacing: -0.3,
        //                         ),
        //                       ),
        //                     const SizedBox(height: 5),
        //                     Wrap(
        //                       spacing: 6,
        //                       runSpacing: 4,
        //                       children: [
        //                         if (showTerminal && device.terminalId.isNotEmpty)
        //                           Container(
        //                             padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        //                             decoration: BoxDecoration(
        //                               color: const Color(0xFFEFF6FF),
        //                               borderRadius: BorderRadius.circular(8),
        //                               border: Border.all(color: const Color(0xFFBFDBFE)),
        //                             ),
        //                             child: Row(
        //                               mainAxisSize: MainAxisSize.min,
        //                               children: [
        //                                 const Icon(Icons.pin_rounded, size: 12, color: Color(0xFF2563EB)),
        //                                 const SizedBox(width: 3),
        //                                 Text(
        //                                   'TID: ${device.terminalId}',
        //                                   style: const TextStyle(
        //                                     fontSize: 11,
        //                                     fontWeight: FontWeight.w700,
        //                                     color: Color(0xFF2563EB),
        //                                   ),
        //                                 ),
        //                               ],
        //                             ),
        //                           ),
        //                         if (showModel && device.modelName.isNotEmpty)
        //                           Container(
        //                             padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        //                             decoration: BoxDecoration(
        //                               color: const Color(0xFFF8FAFC),
        //                               borderRadius: BorderRadius.circular(8),
        //                               border: Border.all(color: const Color(0xFFE2E8F0)),
        //                             ),
        //                             child: Row(
        //                               mainAxisSize: MainAxisSize.min,
        //                               children: [
        //                                 const Icon(Icons.devices_rounded, size: 12, color: Color(0xFF64748B)),
        //                                 const SizedBox(width: 4),
        //                                 Text(
        //                                   device.modelName,
        //                                   style: const TextStyle(
        //                                     fontSize: 11,
        //                                     fontWeight: FontWeight.w600,
        //                                     color: Color(0xFF475569),
        //                                   ),
        //                                 ),
        //                               ],
        //                             ),
        //                           ),
        //                         if (device.merchantName.isNotEmpty)
        //                           Container(
        //                             padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
        //                             decoration: BoxDecoration(
        //                               color: const Color(0xFFF1F5F9),
        //                               borderRadius: BorderRadius.circular(8),
        //                             ),
        //                             child: Row(
        //                               mainAxisSize: MainAxisSize.min,
        //                               children: [
        //                                 const Icon(Icons.storefront_rounded, size: 12, color: Color(0xFF64748B)),
        //                                 const SizedBox(width: 4),
        //                                 Text(
        //                                   device.merchantName,
        //                                   style: const TextStyle(
        //                                     fontSize: 11,
        //                                     fontWeight: FontWeight.w500,
        //                                     color: Color(0xFF475569),
        //                                   ),
        //                                 ),
        //                               ],
        //                             ),
        //                           ),
        //                       ],
        //                     ),
        //                   ],
        //                 ),
        //               ),
        //               const SizedBox(width: 8),
        //
        //               // Status Badge (Active / Blocked)
        //               if (showStatus)
        //                 Column(
        //                   children: [
        //                     Container(
        //                       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        //                       decoration: BoxDecoration(
        //                         color: device.isBlocked ? const Color(0xFFFEF2F2) : const Color(0xFFECFDF5),
        //                         borderRadius: BorderRadius.circular(20),
        //                         border: Border.all(
        //                           color: device.isBlocked ? const Color(0xFFFECACA) : const Color(0xFFA7F3D0),
        //                         ),
        //                       ),
        //                       child: Row(
        //                         mainAxisSize: MainAxisSize.min,
        //                         children: [
        //                           Container(
        //                             width: 7,
        //                             height: 7,
        //                             decoration: BoxDecoration(
        //                               color: device.isBlocked ? const Color(0xFFEF4444) : const Color(0xFF10B981),
        //                               shape: BoxShape.circle,
        //                             ),
        //                           ),
        //                           const SizedBox(width: 6),
        //                           Text(
        //                             device.status,
        //                             style: TextStyle(
        //                               fontSize: 12,
        //                               fontWeight: FontWeight.w700,
        //                               color: device.isBlocked ? const Color(0xFFDC2626) : const Color(0xFF059669),
        //                             ),
        //                           ),
        //                         ],
        //                       ),
        //                     ),
        //                     if (showBlockStatus) ...[
        //                       const SizedBox(width: 12),
        //                       Transform.scale(
        //                         scale: 0.8,
        //                         child: Switch(
        //                           value: device.isBlocked,
        //                           activeTrackColor: const Color(0xFF2563EB),
        //                           onChanged: widget.onToggleBlock,
        //                         ),
        //                       ),
        //                     ],
        //                   ],
        //                 ),
        //             ],
        //           ),
        //           const SizedBox(height: 14),
        //
        //           const Divider(color: Color(0xFFF1F5F9), height: 1),
        //           const SizedBox(height: 12),
        //
        //           // Bottom Bar: Date & Time in Column, Block Switch & Inline Action Buttons
        //           Row(
        //             mainAxisAlignment: MainAxisAlignment.spaceBetween,
        //             children: [
        //               // Date & Time Block
        //               Row(
        //                 children: [
        //                   if (showCreatedDate) ...[
        //
        //                     Builder(
        //                       builder: (context) {
        //                         final dateParts = device.formattedCreatedDate.split('\n');
        //                         final dateStr = dateParts.first;
        //                         final timeStr = dateParts.length > 1 ? dateParts[1] : '';
        //                         return Column(
        //                           crossAxisAlignment: CrossAxisAlignment.start,
        //                           mainAxisSize: MainAxisSize.min,
        //                           children: [
        //                             Text(
        //                               dateStr,
        //                               style: const TextStyle(
        //                                 fontSize: 12,
        //                                 fontWeight: FontWeight.w700,
        //                                 color: Color(0xFF1E293B),
        //                               ),
        //                             ),
        //                             if (timeStr.isNotEmpty)
        //                               Text(
        //                                 timeStr,
        //                                 style: const TextStyle(
        //                                   fontSize: 11,
        //                                   fontWeight: FontWeight.w500,
        //                                   color: Color(0xFF64748B),
        //                                 ),
        //                               ),
        //                           ],
        //                         );
        //                       },
        //                     ),
        //                   ],
        //
        //                 ],
        //               ),
        //               Row(
        //                 children: [
        //                   // Edit
        //                   InkWell(
        //                     onTap: widget.onEdit,
        //                     borderRadius: BorderRadius.circular(6),
        //                     child: Container(
        //                       padding: const EdgeInsets.symmetric(
        //                         horizontal: 10,
        //                         vertical: 6,
        //                       ),
        //                       decoration: BoxDecoration(
        //                         color: Colors.white,
        //                         borderRadius: BorderRadius.circular(6),
        //                         border: Border.all(
        //                           color: const Color(0xFFD1D5DB),
        //                         ),
        //                       ),
        //                       child: Row(
        //                         mainAxisSize: MainAxisSize.min,
        //                         children: const [
        //                           Icon(
        //                             Icons.edit_outlined,
        //                             size: 14,
        //                             color: Color(0xFF374151),
        //                           ),
        //                           SizedBox(width: 5),
        //                           Text(
        //                             'Edit',
        //                             style: TextStyle(
        //                               fontSize: 12,
        //                               fontWeight: FontWeight.w600,
        //                               color: Color(0xFF374151),
        //                             ),
        //                           ),
        //                         ],
        //                       ),
        //                     ),
        //                   ),
        //
        //                   const SizedBox(width: 6),
        //
        //                   // Swap
        //                   InkWell(
        //                     onTap: widget.onSwap,
        //                     borderRadius: BorderRadius.circular(6),
        //                     child: Container(
        //                       padding: const EdgeInsets.symmetric(
        //                         horizontal: 10,
        //                         vertical: 6,
        //                       ),
        //                       decoration: BoxDecoration(
        //                         color: Colors.white,
        //                         borderRadius: BorderRadius.circular(6),
        //                         border: Border.all(
        //                           color: const Color(0xFFD1D5DB),
        //                         ),
        //                       ),
        //                       child: Row(
        //                         mainAxisSize: MainAxisSize.min,
        //                         children: const [
        //                           Icon(
        //                             Icons.swap_horiz,
        //                             size: 15,
        //                             color: Color(0xFF374151),
        //                           ),
        //                           SizedBox(width: 5),
        //                           Text(
        //                             'Swap',
        //                             style: TextStyle(
        //                               fontSize: 12,
        //                               fontWeight: FontWeight.w600,
        //                               color: Color(0xFF374151),
        //                             ),
        //                           ),
        //                         ],
        //                       ),
        //                     ),
        //                   ),
        //
        //                   const SizedBox(width: 6),
        //
        //                   // Delete
        //                   InkWell(
        //                     onTap: widget.onDelete,
        //                     borderRadius: BorderRadius.circular(6),
        //                     child: Container(
        //                       padding: const EdgeInsets.symmetric(
        //                         horizontal: 10,
        //                         vertical: 6,
        //                       ),
        //                       decoration: BoxDecoration(
        //                         color: Colors.white,
        //                         borderRadius: BorderRadius.circular(6),
        //                         border: Border.all(
        //                           color: const Color(0xFFE5B4B4),
        //                         ),
        //                       ),
        //                       child: Row(
        //                         mainAxisSize: MainAxisSize.min,
        //                         children: const [
        //                           Icon(
        //                             Icons.delete_outline,
        //                             size: 14,
        //                             color: Color(0xFFB91C1C),
        //                           ),
        //                           SizedBox(width: 5),
        //                           Text(
        //                             'Delete',
        //                             style: TextStyle(
        //                               fontSize: 12,
        //                               fontWeight: FontWeight.w600,
        //                               color: Color(0xFFB91C1C),
        //                             ),
        //                           ),
        //                         ],
        //                       ),
        //                     ),
        //                   ),
        //                 ],
        //               )
        //               // Action Buttons (Edit, Swap & Delete)
        //               // Row(
        //               //   children: [
        //               //     // Edit Button
        //               //     InkWell(
        //               //       onTap: widget.onEdit,
        //               //       borderRadius: BorderRadius.circular(8),
        //               //       child: Container(
        //               //         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        //               //         decoration: BoxDecoration(
        //               //           color: const Color(0xFFEFF6FF),
        //               //           borderRadius: BorderRadius.circular(8),
        //               //           border: Border.all(color: const Color(0xFFBFDBFE)),
        //               //         ),
        //               //         child: Row(
        //               //           mainAxisSize: MainAxisSize.min,
        //               //           children: const [
        //               //             Icon(Icons.edit_rounded, size: 15, color: Color(0xFF2563EB)),
        //               //             SizedBox(width: 4),
        //               //             Text(
        //               //               'Edit',
        //               //               style: TextStyle(
        //               //                 fontSize: 12,
        //               //                 fontWeight: FontWeight.w700,
        //               //                 color: Color(0xFF2563EB),
        //               //               ),
        //               //             ),
        //               //           ],
        //               //         ),
        //               //       ),
        //               //     ),
        //               //     const SizedBox(width: 8),
        //               //
        //               //     // Swap Button
        //               //     InkWell(
        //               //       onTap: widget.onSwap,
        //               //       borderRadius: BorderRadius.circular(8),
        //               //       child: Container(
        //               //         padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
        //               //         decoration: BoxDecoration(
        //               //           color: const Color(0xFFF5F3FF),
        //               //           borderRadius: BorderRadius.circular(8),
        //               //           border: Border.all(color: const Color(0xFFDDD6FE)),
        //               //         ),
        //               //         child: Row(
        //               //           mainAxisSize: MainAxisSize.min,
        //               //           children: const [
        //               //             Icon(Icons.swap_horiz_rounded, size: 15, color: Color(0xFF7C3AED)),
        //               //             SizedBox(width: 4),
        //               //             Text(
        //               //               'Swap',
        //               //               style: TextStyle(
        //               //                 fontSize: 12,
        //               //                 fontWeight: FontWeight.w700,
        //               //                 color: Color(0xFF7C3AED),
        //               //               ),
        //               //             ),
        //               //           ],
        //               //         ),
        //               //       ),
        //               //     ),
        //               //     const SizedBox(width: 8),
        //               //
        //               //     // Delete Button
        //               //     InkWell(
        //               //       onTap: widget.onDelete,
        //               //       borderRadius: BorderRadius.circular(8),
        //               //       child: Container(
        //               //         padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
        //               //         decoration: BoxDecoration(
        //               //           color: const Color(0xFFFEF2F2),
        //               //           borderRadius: BorderRadius.circular(8),
        //               //           border: Border.all(color: const Color(0xFFFECACA)),
        //               //         ),
        //               //         child: Row(
        //               //           mainAxisSize: MainAxisSize.min,
        //               //           children: const [
        //               //             Icon(Icons.delete_outline_rounded, size: 15, color: Color(0xFFDC2626)),
        //               //             SizedBox(width: 4),
        //               //             Text(
        //               //               'Delete',
        //               //               style: TextStyle(
        //               //                 fontSize: 12,
        //               //                 fontWeight: FontWeight.w700,
        //               //                 color: Color(0xFFDC2626),
        //               //               ),
        //               //             ),
        //               //           ],
        //               //         ),
        //               //       ),
        //               //     ),
        //               //   ],
        //               // ),
        //             ],
        //           ),
        //         ],
        //       ),
        //     ),
        //   ),
        //   ),
        // ),
      ),
    );
  }
}
