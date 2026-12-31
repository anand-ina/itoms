import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/widgets/custom_loader.dart';
import '../../../../shared_widgets/main_layout.dart';
import '../../../device_management/data/models/device_item_model.dart';
import '../../../device_management/data/models/merchant_item_model.dart';
import '../../../device_management/data/models/store_item_model.dart';
import '../../../home/data/models/model_count_report_model.dart';
import '../../../home/presentation/widgets/device_models_chart.dart';
import '../../constants/merchant_constants.dart';
import '../../data/models/package_file_item_model.dart';
import '../../data/repositories/merchant_repository.dart';
import '../cubit/merchant_cubit.dart';
import '../cubit/merchant_state.dart';

class MerchantManagementScreen extends StatelessWidget {
  const MerchantManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => MerchantCubit(
        repository: MerchantRepository(apiClient: ApiClient()),
      )..fetchInitialData(),
      child: const _MerchantManagementContent(),
    );
  }
}

class _MerchantManagementContent extends StatefulWidget {
  const _MerchantManagementContent();

  @override
  State<_MerchantManagementContent> createState() => _MerchantManagementContentState();
}

class _MerchantManagementContentState extends State<_MerchantManagementContent> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _storeSearchController = TextEditingController();
  final TextEditingController _terminalSearchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode();
  final PageController _tabPageController = PageController();
  final List<GlobalKey> _tabHeaderKeys = List.generate(7, (_) => GlobalKey());

  bool _isMerchantSearchExpanded = false;
  bool _isProgrammaticTabChange = false;
  String _lastTabScopeKey = '';

  @override
  void dispose() {
    _searchController.dispose();
    _storeSearchController.dispose();
    _terminalSearchController.dispose();
    _searchFocusNode.dispose();
    _tabPageController.dispose();
    super.dispose();
  }

  void _toggleMerchantSearch(bool expand) {
    setState(() => _isMerchantSearchExpanded = expand);
    if (expand) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _searchFocusNode.requestFocus();
      });
    } else {
      _searchFocusNode.unfocus();
      if (_searchController.text.isNotEmpty) {
        _searchController.clear();
        context.read<MerchantCubit>().searchMerchants('');
      }
    }
  }

  void _scrollTabHeaderIntoView(int index) {
    if (index < 0 || index >= _tabHeaderKeys.length) return;
    final tabContext = _tabHeaderKeys[index].currentContext;
    if (tabContext != null) {
      Scrollable.ensureVisible(
        tabContext,
        duration: const Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
        alignment: 0.5,
      );
    }
  }

  Future<void> _selectTab(int index, {bool animate = true}) async {
    final cubit = context.read<MerchantCubit>();
    cubit.changeTab(index);
    _scrollTabHeaderIntoView(index);
    if (!_tabPageController.hasClients) return;
    final currentPage = _tabPageController.page?.round() ?? 0;
    if (currentPage == index) return;

    _isProgrammaticTabChange = true;
    try {
      if (animate) {
        await _tabPageController.animateToPage(
          index,
          duration: const Duration(milliseconds: 260),
          curve: Curves.easeOutCubic,
        );
      } else {
        _tabPageController.jumpToPage(index);
      }
    } finally {
      _isProgrammaticTabChange = false;
    }
  }

  void _syncTabControllerWithState(MerchantLoaded state) {
    final scopeKey = '${state.selectedMerchant?.id ?? ''}_${state.selectedStore?.id ?? ''}';
    final tabCount = state.selectedStore != null ? 6 : 7;
    final targetIndex = state.selectedTab.clamp(0, tabCount - 1);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_tabPageController.hasClients || _isProgrammaticTabChange) return;
      final currentPage = _tabPageController.page?.round() ?? 0;
      if (_lastTabScopeKey != scopeKey) {
        _lastTabScopeKey = scopeKey;
        if (currentPage != targetIndex) {
          _tabPageController.jumpToPage(targetIndex);
        }
        _scrollTabHeaderIntoView(targetIndex);
      } else if (currentPage != targetIndex) {
        _isProgrammaticTabChange = true;
        _tabPageController
            .animateToPage(
              targetIndex,
              duration: const Duration(milliseconds: 260),
              curve: Curves.easeOutCubic,
            )
            .whenComplete(() => _isProgrammaticTabChange = false);
        _scrollTabHeaderIntoView(targetIndex);
      }
    });
  }

  String _formatDate(int timestamp) {
    if (timestamp <= 0) return '-';
    final dt = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}, ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}:${dt.second.toString().padLeft(2, '0')}';
  }

  void _showBottomSheet(BuildContext context, Widget child) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      sheetAnimationStyle: const AnimationStyle(
        duration: Duration(milliseconds: 340),
        reverseDuration: Duration(milliseconds: 240),
        curve: Curves.easeOutCubic,
      ),
      builder: (_) => child,
    );
  }

  void _showSnackBar(BuildContext context, String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline_rounded : Icons.check_circle_rounded,
              color: Colors.white,
              size: 18,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
            ),
          ],
        ),
        backgroundColor: isError ? const Color(0xFFEF4444) : const Color(0xFF10B981),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  void _showAddMerchantDialog(BuildContext context) {
    _showBottomSheet(context, _AddMerchantDialog(parentContext: context));
  }

  void _showEditMerchantDialog(BuildContext context, MerchantItemModel merchant) {
    _showBottomSheet(
      context,
      _EditMerchantDialog(parentContext: context, merchant: merchant),
    );
  }

  void _showUploadMerchantsDialog(BuildContext context) {
    _showBottomSheet(context, const _UploadMerchantsDialog());
  }

  void _showDeleteMerchantDialog(BuildContext parentContext, MerchantItemModel merchant) {
    final cubit = parentContext.read<MerchantCubit>();
    final messenger = ScaffoldMessenger.of(parentContext);
    bool isDeleting = false;

    showDialog<void>(
      context: parentContext,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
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
                        Icon(Icons.warning_amber_rounded, color: Color(0xFFDC2626), size: 24),
                        SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            MerchantConstants.deleteMerchantTitle,
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF2A2F3B),
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    const Text(
                      MerchantConstants.deleteMerchantMessage,
                      style: TextStyle(fontSize: 14, color: Color(0xFF6B7385)),
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        OutlinedButton(
                          onPressed: isDeleting ? null : () => Navigator.of(dialogContext).pop(),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF2A2F3B),
                            side: const BorderSide(color: Color(0xFFC3C8D3)),
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: const Text(MerchantConstants.btnCancel),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: isDeleting
                              ? null
                              : () async {
                                  setDialogState(() => isDeleting = true);
                                  final result = await cubit.deleteMerchant(merchant.id);
                                  if (dialogContext.mounted) {
                                    Navigator.of(dialogContext).pop();
                                  }
                                  messenger.showSnackBar(
                                    SnackBar(
                                      content: Text(result.message),
                                      backgroundColor: result.success
                                          ? const Color(0xFF10B981)
                                          : const Color(0xFFEF4444),
                                      behavior: SnackBarBehavior.floating,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                    ),
                                  );
                                },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFDC2626),
                            foregroundColor: Colors.white,
                            elevation: 0,
                            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                          ),
                          child: isDeleting
                              ? const CustomDualRingLoader(size: 18, onDarkBackground: true)
                              : const Text(MerchantConstants.btnConfirm),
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

  void _showChangeDeviceLimitDialog(BuildContext context, MerchantItemModel merchant) {
    _showBottomSheet(
      context,
      _ChangeDeviceLimitDialog(parentContext: context, merchant: merchant),
    );
  }

  void _showUpdateMaxRkiDialog(BuildContext context, MerchantItemModel merchant) {
    _showBottomSheet(
      context,
      _UpdateMaxRkiDialog(parentContext: context, merchant: merchant),
    );
  }

  void _showQuickMerchantPreview(BuildContext context, MerchantItemModel merchant) {
    _showBottomSheet(
      context,
      _SheetShell(
        icon: Icons.storefront_rounded,
        title: merchant.name,
        subtitle: 'Merchant ID: ${merchant.merchantGivenId.isNotEmpty ? merchant.merchantGivenId : '-'}',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildPreviewLine('Status', merchant.status.isNotEmpty ? merchant.status.toUpperCase() : '-'),
            _buildPreviewLine('Contact Name', merchant.contactName.isNotEmpty ? merchant.contactName : '-'),
            _buildPreviewLine('Email', merchant.email.isNotEmpty ? merchant.email : '-'),
            _buildPreviewLine('Phone', merchant.phone.isNotEmpty ? merchant.phone : '-'),
            _buildPreviewLine('MFA Required', merchant.isOtpRequired ? 'YES' : 'NO'),
            _buildPreviewLine('Devices', '${merchant.currentDeviceCount} / ${merchant.maxDeviceCount}'),
            _buildPreviewLine('RKI Keys', '${merchant.currentRkiCount} / ${merchant.maxRkiCount}'),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton.icon(
                  onPressed: () {
                    final idToCopy = merchant.merchantGivenId.isNotEmpty ? merchant.merchantGivenId : merchant.id;
                    Clipboard.setData(ClipboardData(text: idToCopy));
                    Navigator.of(context).pop();
                    _showSnackBar(context, 'Merchant ID copied to clipboard');
                  },
                  icon: const Icon(Icons.copy_rounded, size: 16),
                  label: const Text('Copy ID'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF1090F0),
                    side: const BorderSide(color: Color(0xFFD9EDFF)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1090F0),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text('Close'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPreviewLine(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFF6B7385),
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                fontSize: 12.5,
                color: Color(0xFF181B24),
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MainLayout(
      currentRoute: AppRoutes.merchant,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Breadcrumb & Page Title (matching web Plus Jakarta Sans / Inter)
          Text(
            MerchantConstants.pageTitle,
            style: AppTheme.headingStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: AppTheme.textHeading,
            ),
          ),
          const SizedBox(height: 4),
          const Row(
            children: [
              Text(
                'Administration',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppTheme.primaryBlueDark,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(width: 4),
              Icon(Icons.chevron_right_rounded, size: 16, color: AppTheme.chevronColor),
              SizedBox(width: 4),
              Text(
                'Merchant Management',
                style: TextStyle(
                  fontSize: 12.5,
                  color: AppTheme.textSecondary,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          BlocBuilder<MerchantCubit, MerchantState>(
            builder: (context, state) {
              if (state is MerchantLoading) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 80),
                  child: CustomLoader(size: 72),
                );
              }

              if (state is MerchantError) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFEF2F2),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFFCA5A5)),
                  ),
                  child: Text(
                    state.message,
                    style: const TextStyle(color: Color(0xFFDC2626), fontSize: 14),
                  ),
                );
              }

              if (state is MerchantLoaded) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Section 1: Merchants Accordion Container
                    _buildMerchantsListContainer(context, state),
                    const SizedBox(height: 10),

                    // Section 2: Merchant Overview Card
                    _buildMerchantDetailsCard(context, state),
                  ],
                );
              }

              return const SizedBox.shrink();
            },
          ),
          const SizedBox(height: 36),
        ],
      ),
    );
  }

  Widget _buildMerchantsListContainer(BuildContext context, MerchantLoaded state) {
    final filtered = state.filteredMerchants;
    final selectedMerchant = state.selectedMerchant;
    final isSelectedExpanded = selectedMerchant != null &&
        state.expandedMerchantIds.contains(selectedMerchant.id);
    final expandedStores = isSelectedExpanded ? state.selectedMerchantStores : <StoreItemModel>[];

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE0E7)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF181B24).withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header Row: hides "Merchants" title & expands search full-width when clicked
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            switchInCurve: Curves.easeOutCubic,
            switchOutCurve: Curves.easeInCubic,
            child: _isMerchantSearchExpanded
                ? SizedBox(
                    key: const ValueKey('merchant_search_expanded'),
                    height: 40,
                    child: TextField(
                      controller: _searchController,
                      focusNode: _searchFocusNode,
                      onChanged: (val) => context.read<MerchantCubit>().searchMerchants(val),
                      style: const TextStyle(fontSize: 13.5, color: AppTheme.textHeading),
                      decoration: InputDecoration(
                        hintText: MerchantConstants.searchPlaceholder,
                        hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF9199A9)),
                        prefixIcon: const Icon(Icons.search_rounded, size: 18, color: Color(0xFF1090F0)),
                        suffixIcon: IconButton(
                          tooltip: 'Close search',
                          visualDensity: VisualDensity.compact,
                          icon: const Icon(Icons.close_rounded, size: 18, color: Color(0xFF6B7385)),
                          onPressed: () => _toggleMerchantSearch(false),
                        ),
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                        filled: true,
                        fillColor: const Color(0xFFF6F7F9),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: Color(0xFFDDE0E7)),
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: Color(0xFFDDE0E7)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(color: Color(0xFF2F93F7), width: 1.5),
                        ),
                      ),
                    ),
                  )
                : Row(
                    key: const ValueKey('merchant_header_row'),
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        MerchantConstants.merchantsHeader,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.textCardHeading,
                        ),
                      ),
                      Row(
                        children: [
                          Tooltip(
                            message: MerchantConstants.searchPlaceholder,
                            child: InkWell(
                              onTap: () => _toggleMerchantSearch(true),
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFEEF7FF),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.search_rounded, size: 18, color: Color(0xFF1090F0)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Tooltip(
                            message: MerchantConstants.addMerchantTitle,
                            child: InkWell(
                              onTap: () => _showAddMerchantDialog(context),
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFEEF7FF),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.add_rounded, size: 18, color: Color(0xFF1090F0)),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Tooltip(
                            message: MerchantConstants.uploadMerchantsTitle,
                            child: InkWell(
                              onTap: () => _showUploadMerchantsDialog(context),
                              borderRadius: BorderRadius.circular(16),
                              child: Container(
                                width: 32,
                                height: 32,
                                decoration: const BoxDecoration(
                                  color: Color(0xFFEEF7FF),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(Icons.cloud_upload_rounded, size: 16, color: Color(0xFF1090F0)),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
          ),
          const SizedBox(height: 12),

          // Single Horizontal Scrollable Row of Expandable Merchant Dropdowns
          if (filtered.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: Text(
                  MerchantConstants.noMerchantsFound,
                  style: TextStyle(fontSize: 13, color: Color(0xFF6B7385)),
                ),
              ),
            )
          else
            SizedBox(
              height: 42,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: filtered.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final merchant = filtered[index];
                  final isSelected = state.selectedMerchant?.id == merchant.id;
                  final isExpanded = state.expandedMerchantIds.contains(merchant.id);

                  return _buildMerchantDropdownChip(
                    context,
                    merchant,
                    isSelected,
                    isExpanded,
                  );
                },
              ),
            ),

          // Expandable Stores Row directly below the single merchant row
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeOutCubic,
            alignment: Alignment.topCenter,
            child: isSelectedExpanded
                ? Padding(
                    padding: const EdgeInsets.only(top: 10),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF6F7F9),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: const Color(0xFFECEEF2)),
                      ),
                      child: expandedStores.isEmpty
                          ? Row(
                              children: [
                                const Icon(Icons.storefront_outlined, size: 14, color: Color(0xFF9199A9)),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    '${selectedMerchant.name}: ${MerchantConstants.noStoresFound}',
                                    style: const TextStyle(fontSize: 12, color: Color(0xFF9199A9)),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                              ],
                            )
                          : SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              physics: const BouncingScrollPhysics(),
                              child: Row(
                                children: expandedStores.map((store) {
                                  final isStoreSelected = state.selectedStore?.id == store.id;
                                  return Padding(
                                    padding: const EdgeInsets.only(right: 8),
                                    child: InkWell(
                                      onTap: () => context.read<MerchantCubit>().selectStore(store),
                                      borderRadius: BorderRadius.circular(8),
                                      child: Container(
                                        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                                        decoration: BoxDecoration(
                                          color: isStoreSelected ? AppTheme.appAccentTint : Colors.white,
                                          borderRadius: BorderRadius.circular(8),
                                          border: Border.all(
                                            color: isStoreSelected
                                                ? AppTheme.primaryBlueLight
                                                : AppTheme.borderColor,
                                          ),
                                        ),
                                        child: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Icon(
                                              Icons.storefront_rounded,
                                              size: 13.5,
                                              color: isStoreSelected
                                                  ? AppTheme.appAccentBlue
                                                  : const Color(0xFF6B7385),
                                            ),
                                            const SizedBox(width: 6),
                                            Text(
                                              store.name,
                                              style: TextStyle(
                                                fontSize: 12.5,
                                                fontWeight: isStoreSelected ? FontWeight.w600 : FontWeight.w500,
                                                color: isStoreSelected
                                                    ? AppTheme.appAccentBlue
                                                    : AppTheme.textMuted,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              ),
                            ),
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }

  Widget _buildMerchantDropdownChip(
    BuildContext context,
    MerchantItemModel merchant,
    bool isSelected,
    bool isExpanded,
  ) {
    return Material(
      color: isSelected ? AppTheme.appAccentTint : const Color(0xFFF6F7F9),
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: () => context.read<MerchantCubit>().toggleMerchantExpansion(merchant.id),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: isSelected ? AppTheme.primaryBlueLight : AppTheme.dividerColor,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                merchant.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13.5,
                  fontWeight: isSelected ? FontWeight.w600 : FontWeight.w500,
                  color: isSelected ? AppTheme.appAccentBlue : AppTheme.textMuted,
                ),
              ),
              const SizedBox(width: 4),
              AnimatedRotation(
                turns: isExpanded ? 0.5 : 0.0,
                duration: const Duration(milliseconds: 200),
                child: Icon(
                  Icons.keyboard_arrow_down_rounded,
                  size: 18,
                  color: isSelected ? AppTheme.appAccentBlue : AppTheme.textMuted,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

   Widget _buildMerchantDetailsCard(BuildContext context, MerchantLoaded state) {
    final merchant = state.selectedMerchant;

    if (state.isDetailsLoading) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(60),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFDDE0E7)),
        ),
        child: const CustomLoader(size: 64),
      );
    }

    if (merchant == null) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(40),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFDDE0E7)),
        ),
        child: const Text(
          MerchantConstants.selectMerchantPrompt,
          style: TextStyle(fontSize: 13, color: Color(0xFF6B7385)),
        ),
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE0E7)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF181B24).withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child:
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Top Card Header Row (Store icon + Merchant Toggle + Name + Action Icons)
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFF6F7F9), Color(0xFFEEF7FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              border: Border(
                bottom: BorderSide(color: const Color(0xFF1090F0).withValues(alpha: 0.1)),
              ),
            ),
            child: Row(
              children: [
                // Storefront Icon Badge with Gradient & Soft Glow Shadow
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFEEF7FF), Color(0xFFDBEAFE)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFD9EDFF), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF1090F0).withValues(alpha: 0.12),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.storefront_rounded, size: 28, color: Color(0xFF1090F0)),
                ),
                const SizedBox(width: 14),

                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text(
                            MerchantConstants.labelMerchant,
                            style: TextStyle(
                              fontSize: 14,
                              color: AppTheme.textSub,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Status Badge reflecting actual merchant status
                          Builder(
                            builder: (_) {
                              final isActive = merchant.status.isEmpty ||
                                  merchant.status.toUpperCase() == 'ACTIVE' ||
                                  merchant.status.toUpperCase() == 'A';
                              final badgeColor = isActive
                                  ? const Color(0xFF1090F0)
                                  : const Color(0xFF6B7385);
                              return Container(
                                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                                decoration: BoxDecoration(
                                  color: badgeColor,
                                  borderRadius: BorderRadius.circular(14),
                                  boxShadow: [
                                    BoxShadow(
                                      color: badgeColor.withValues(alpha: 0.3),
                                      blurRadius: 6,
                                      offset: const Offset(0, 2),
                                    ),
                                  ],
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Container(
                                      width: 5,
                                      height: 5,
                                      decoration: const BoxDecoration(
                                        color: Colors.white,
                                        shape: BoxShape.circle,
                                      ),
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      isActive ? 'ON' : 'OFF',
                                      style: const TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        merchant.name,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: AppTheme.appAccentBlue,
                        ),
                      ),
                    ],
                  ),
                ),

                // Utility Action Icon Buttons matching web (Package Files, Config Files, Parameters, Quick View)
                Column(
                  children: [
                    _buildHeaderActionBtn(
                      icon: Icons.inventory_2_outlined,
                      tooltip: MerchantConstants.tabPackageFiles,
                      onTap: () => _selectTab(state.selectedStore != null ? 4 : 5),
                    ),
                    const SizedBox(height: 8),
                    _buildHeaderActionBtn(
                      icon: Icons.description_outlined,
                      tooltip: MerchantConstants.tabConfigFiles,
                      onTap: () => _selectTab(state.selectedStore != null ? 3 : 4),
                    ),
                  ],
                ),
                const SizedBox(width: 8),
                Column(
                  children: [
                    _buildHeaderActionBtn(
                      icon: Icons.tune_rounded,
                      tooltip: MerchantConstants.tabParameters,
                      onTap: () => _selectTab(state.selectedStore != null ? 2 : 3),
                    ),
                    const SizedBox(height: 8),
                    _buildHeaderActionBtn(
                      icon: Icons.remove_red_eye_outlined,
                      tooltip: MerchantConstants.tooltipQuickView,
                      onTap: () => _showQuickMerchantPreview(context, merchant),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFDDE0E7)),

          _buildSubNavigationTabs(context, state),
          const Divider(height: 1, color: Color(0xFFDDE0E7)),

          _buildSwipeableTabContent(context, state, merchant),
        ],
      ),
    );
  }

  // Overview Tab View
  Widget _buildOverviewTabContent(BuildContext context, MerchantLoaded state, MerchantItemModel merchant) {
    final storeCount = state.selectedMerchantStores.length;

    return Padding(
      padding: const EdgeInsets.all(15),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                MerchantConstants.merchantInformationHeader,
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.textHeading,
                ),
              ),
              Row(
                children: [
                  Tooltip(
                    message: MerchantConstants.editMerchantTitle,
                    child: InkWell(
                      onTap: () => _showEditMerchantDialog(context, merchant),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEF7FF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.edit_rounded, size: 16, color: Color(0xFF1090F0)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Tooltip(
                    message: MerchantConstants.deleteMerchantTitle,
                    child: InkWell(
                      onTap: () => _showDeleteMerchantDialog(context, merchant),
                      borderRadius: BorderRadius.circular(8),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: const Color(0xFFFEF2F2),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: const Icon(Icons.delete_outline_rounded, size: 16, color: Color(0xFFEF4444)),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 12),

          InkWell(
            onTap: () => _showChangeDeviceLimitDialog(context, merchant),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${MerchantConstants.labelMaxDeviceCount}: ${merchant.maxDeviceCount}',
                    style: const TextStyle(fontSize: 13.5, color: AppTheme.textMuted, fontWeight: FontWeight.w400),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.edit_rounded, size: 14, color: AppTheme.primaryBlue),
                ],
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${MerchantConstants.labelAvailableDeviceCount}: ${merchant.maxDeviceCount - merchant.currentDeviceCount > 0 ? merchant.maxDeviceCount - merchant.currentDeviceCount : 0}',
            style: const TextStyle(fontSize: 13.5, color: AppTheme.textMuted, fontWeight: FontWeight.w400),
          ),
          const SizedBox(height: 8),
          InkWell(
            onTap: () => _showUpdateMaxRkiDialog(context, merchant),
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${MerchantConstants.labelMaxRkiCount}: ${merchant.maxRkiCount}',
                    style: const TextStyle(fontSize: 13.5, color: AppTheme.textMuted, fontWeight: FontWeight.w400),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.edit_rounded, size: 14, color: AppTheme.primaryBlue),
                ],
              ),
            ),
          ),
          const SizedBox(height: 2),
          Text(
            '${MerchantConstants.labelAvailableRkiCount}: ${merchant.maxRkiCount - merchant.currentRkiCount > 0 ? merchant.maxRkiCount - merchant.currentRkiCount : 0}',
            style: const TextStyle(fontSize: 13.5, color: AppTheme.textMuted, fontWeight: FontWeight.w400),
          ),
          const SizedBox(height: 20),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow(
                      icon: Icons.person_add_alt_1_rounded,
                      text: merchant.contactName.isNotEmpty ? merchant.contactName : '-',
                    ),
                    const SizedBox(height: 14),
                    _buildDetailRow(
                      icon: Icons.phone_rounded,
                      text: merchant.phone.isNotEmpty ? merchant.phone : '-',
                    ),
                    const SizedBox(height: 14),
                    _buildDetailRow(
                      icon: Icons.person_outline_rounded,
                      text: merchant.merchantGivenId.isNotEmpty
                          ? merchant.merchantGivenId
                          : (merchant.id.isNotEmpty ? merchant.id : '-'),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow(
                      icon: Icons.add_circle_outline_rounded,
                      text: '${MerchantConstants.labelCreationDate}: ${_formatDate(merchant.createdTs)}',
                      iconBgColor: AppTheme.primaryBlueTint,
                      iconColor: AppTheme.primaryBlue,
                      textColor: AppTheme.textHeading,
                    ),
                    const SizedBox(height: 14),
                    _buildDetailRow(
                      icon: Icons.refresh_rounded,
                      text: '${MerchantConstants.labelUpdateDate}: ${_formatDate(merchant.updatedTs)}',
                      iconBgColor: AppTheme.primaryBlueTint,
                      iconColor: AppTheme.primaryBlue,
                      textColor: AppTheme.textHeading,
                    ),
                    const SizedBox(height: 14),
                    _buildDetailRow(
                      icon: Icons.mail_outline_rounded,
                      text: merchant.email.isNotEmpty ? merchant.email : '-',
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F7F9),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFDDE0E7)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEF7FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.storefront_rounded, size: 20, color: Color(0xFF1090F0)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              MerchantConstants.labelStoreCount,
                              style: TextStyle(fontSize: 12, color: Color(0xFF6B7385), fontWeight: FontWeight.w500),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${MerchantConstants.labelCount}: $storeCount',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF181B24)),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF6F7F9),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFDDE0E7)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEEF7FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.developer_board_rounded, size: 20, color: Color(0xFF1090F0)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              MerchantConstants.labelTerminalCount,
                              style: TextStyle(fontSize: 12, color: Color(0xFF6B7385), fontWeight: FontWeight.w500),
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${MerchantConstants.labelCount}: ${merchant.currentDeviceCount}',
                              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF181B24)),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // Device Models Chart (Exact UI as Home Screen)
          DeviceModelsChart(
            modelReport: ModelCountReportModel(
              items: state.selectedMerchantModels,
              totalCount: state.selectedMerchantModels.fold(0, (sum, item) => sum + item.count),
            ),
          ),
        ],
      ),
    );
  }

  void _showAddStoreDialog(BuildContext parentContext, MerchantItemModel merchant) {
    _showBottomSheet(
      parentContext,
      _AddStoreDialog(parentContext: parentContext, merchant: merchant),
    );
  }

  // Stores Tab View (Container Card List View)
  Widget _buildStoresTabContent(BuildContext context, MerchantLoaded state) {
    final stores = state.filteredStores;
    final merchant = state.selectedMerchant;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Search Field wired to live filter
          TextField(
            controller: _storeSearchController,
            onChanged: (val) => context.read<MerchantCubit>().searchStores(val),
            decoration: InputDecoration(
              hintText: MerchantConstants.searchStoresPlaceholder,
              hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF9199A9)),
              prefixIcon: const Icon(Icons.search_rounded, size: 18, color: Color(0xFF9199A9)),
              suffixIcon: state.storeSearchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18, color: Color(0xFF9199A9)),
                      onPressed: () {
                        _storeSearchController.clear();
                        context.read<MerchantCubit>().searchStores('');
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              filled: true,
              fillColor: const Color(0xFFF6F7F9),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFDDE0E7)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFDDE0E7)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFF1090F0), width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 14),

          // Row 2: Refresh & + Add Store Buttons Row
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: merchant == null
                      ? null
                      : () => context.read<MerchantCubit>().selectMerchant(merchant.id),
                  icon: const Icon(Icons.refresh_rounded, size: 16, color: Color(0xFF1090F0)),
                  label: const Text(
                    MerchantConstants.btnRefresh,
                    style: TextStyle(color: Color(0xFF1090F0), fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFD9EDFF)),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: merchant == null
                      ? null
                      : () => _showAddStoreDialog(context, merchant),
                  icon: const Icon(Icons.add_rounded, size: 16, color: Colors.white),
                  label: const Text(
                    MerchantConstants.btnAddStore,
                    style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1090F0),
                    elevation: 0,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                    padding: const EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),

          // Stores Container List
          if (stores.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(40),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFDDE0E7)),
              ),
              child: const Text(
                MerchantConstants.noStoresFound,
                style: TextStyle(fontSize: 13, color: Color(0xFF6B7385)),
              ),
            )
          else
            Column(
              children: stores.map((store) => _buildStoreContainerCard(store)).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildStoreContainerCard(StoreItemModel store) {
    final activationDateStr = store.updatedTs > 0 ? _formatDate(store.updatedTs) : '-';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE0E7)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF181B24).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Main Card Body
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row: Store Icon + Name & Contact + Edit/Delete Action Buttons
                Row(
                  children: [
                    // Icon Badge
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFEEF7FF), Color(0xFFDBEAFE)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFD9EDFF)),
                      ),
                      child: const Icon(Icons.storefront_rounded, size: 22, color: Color(0xFF1090F0)),
                    ),
                    const SizedBox(width: 12),

                    // Store Name & Contact
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            store.name,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF181B24),
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            store.contactName.isNotEmpty
                                ? 'Contact: ${store.contactName}'
                                : 'Merchant: ${store.merchantName}',
                            style: const TextStyle(fontSize: 12, color: Color(0xFF6B7385), fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),

                    // Action Buttons (Edit & Delete)
                    Column(
                      children: [
                        Tooltip(
                          message: 'Store Details',
                          child: InkWell(
                            onTap: () => _showSnackBar(
                              context,
                              'Store update API is not configured yet for ${store.name}',
                              isError: true,
                            ),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEEF7FF),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFFD9EDFF)),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.edit_outlined, size: 14, color: Color(0xFF1090F0)),
                                  SizedBox(width: 4),
                                  Text(
                                    MerchantConstants.btnEdit,
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1090F0)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                        Tooltip(
                          message: 'Delete Store',
                          child: InkWell(
                            onTap: () => _showSnackBar(
                              context,
                              'Store delete API is not configured yet for ${store.name}',
                              isError: true,
                            ),
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFFFCA5A5)),
                              ),
                              child: const Row(
                                children: [
                                  Icon(Icons.delete_outline_rounded, size: 14, color: Color(0xFFDC2626)),
                                  SizedBox(width: 4),
                                  Text(
                                    MerchantConstants.btnDelete,
                                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFDC2626)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Metrics Badges Row (Heartbeat, Max Devices, Active Devices)
                Row(
                  children: [
                    _buildMetricChip(
                      icon: Icons.timer_outlined,
                      label: MerchantConstants.labelHeartBeat,
                      value: '${store.heartBeatTimeInterval}m',
                      color: const Color(0xFF6366F1),
                    ),
                    const SizedBox(width: 10),
                    _buildMetricChip(
                      icon: Icons.devices_rounded,
                      label: MerchantConstants.labelMaxDevices,
                      value: '${store.maxDeviceCount}',
                      color: const Color(0xFF0EA5E9),
                    ),
                    const SizedBox(width: 10),
                    _buildMetricChip(
                      icon: Icons.developer_board_rounded,
                      label: MerchantConstants.labelActiveDevices,
                      value: '${store.currentDeviceCount}',
                      color: const Color(0xFF10B981),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Footer Row (Status Pill & Activation Date)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFFF6F7F9),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
              border: Border(top: BorderSide(color: Color(0xFFECEEF2))),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Status Badge with Green Indicator Dot
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFECFDF5),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Color(0xFF047857),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        store.status.isNotEmpty ? store.status.toUpperCase() : 'ACTIVE',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF047857)),
                      ),
                    ],
                  ),
                ),

                // Activation Date
                Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded, size: 12, color: Color(0xFF6B7385)),
                    const SizedBox(width: 6),
                    Text(
                      'Activated: $activationDateStr',
                      style: const TextStyle(fontSize: 11, color: Color(0xFF6B7385), fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetricChip({
    required IconData icon,
    required String label,
    required String value,
    required Color color,
  }) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.06),
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: color.withValues(alpha: 0.2)),
        ),
        child: Row(
          children: [
            Icon(icon, size: 15, color: color.withValues(alpha: 0.6)),
            const SizedBox(width: 6),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(fontSize: 8, color: color.withValues(alpha: 0.6), fontWeight: FontWeight.w600),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    value,
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: color),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Terminals Tab View (Dynamic Container Card List View)
  Widget _buildTerminalsTabContent(BuildContext context, MerchantLoaded state) {
    final devices = state.filteredDevices;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Field wired to live filter
          TextField(
            controller: _terminalSearchController,
            onChanged: (val) => context.read<MerchantCubit>().searchTerminals(val),
            decoration: InputDecoration(
              hintText: 'Search across all fields...',
              hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF9199A9)),
              prefixIcon: const Icon(Icons.search_rounded, size: 18, color: Color(0xFF9199A9)),
              suffixIcon: state.terminalSearchQuery.isNotEmpty
                  ? IconButton(
                      icon: const Icon(Icons.close_rounded, size: 18, color: Color(0xFF9199A9)),
                      onPressed: () {
                        _terminalSearchController.clear();
                        context.read<MerchantCubit>().searchTerminals('');
                      },
                    )
                  : null,
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              filled: true,
              fillColor: const Color(0xFFF6F7F9),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFDDE0E7)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFFDDE0E7)),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
                borderSide: const BorderSide(color: Color(0xFF1090F0), width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 20),

          // Terminals Dynamic Container Cards List
          if (devices.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(40),
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFFDDE0E7)),
              ),
              child: const Text(
                MerchantConstants.noTerminalsFound,
                style: TextStyle(fontSize: 13, color: Color(0xFF6B7385)),
              ),
            )
          else
            Column(
              children: devices.map((device) => _buildTerminalContainerCard(device)).toList(),
            ),
        ],
      ),
    );
  }

  Widget _buildTerminalContainerCard(DeviceItemModel device) {
    final serialNumber = device.serialNumber.isNotEmpty ? device.serialNumber : ' ';
    final terminalId = device.terminalId.isNotEmpty ? device.terminalId : ' ';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFDDE0E7)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF181B24).withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFFEEF2FF), Color(0xFFE0E7FF)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFC7D2FE)),
                      ),
                      child: const Icon(Icons.point_of_sale_rounded, size: 22, color: Color(0xFF4F46E5)),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'SERIAL NUMBER',
                                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF6B7385), letterSpacing: 0.5),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  serialNumber,
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF181B24)),
                                ),
                              ],
                            ),
                          ),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'TERMINAL ID',
                                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF6B7385), letterSpacing: 0.5),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  terminalId,
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF181B24)),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    Tooltip(
                      message: 'View Terminal Logs',
                      child: InkWell(
                        onTap: () => Navigator.of(context).pushNamed(
                          AppRoutes.deviceDetail,
                          arguments: device,
                        ),
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEEF7FF),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFD9EDFF)),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.visibility_rounded, size: 16, color: Color(0xFF1090F0)),
                              SizedBox(width: 4),
                              Text(
                                MerchantConstants.btnLogs,
                                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1090F0)),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                if (device.modelName.isNotEmpty || device.storeName.isNotEmpty) ...[
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 16,
                    runSpacing: 4,
                    children: [
                      if (device.modelName.isNotEmpty)
                        Text(
                          'Model: ${device.modelName}',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF3E4453), fontWeight: FontWeight.w500),
                        ),
                      if (device.storeName.isNotEmpty)
                        Text(
                          'Store: ${device.storeName}',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF3E4453), fontWeight: FontWeight.w500),
                        ),
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                const Divider(height: 1, color: Color(0xFFECEEF2)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text(
                      MerchantConstants.labelTransactions,
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF6B7385)),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.of(context).pushNamed(
                        AppRoutes.deviceDetail,
                        arguments: device,
                      ),
                      icon: const Icon(Icons.credit_card_rounded, size: 14, color: Colors.white),
                      label: const Text(MerchantConstants.labelCard, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF6366F1),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => Navigator.of(context).pushNamed(
                        AppRoutes.deviceDetail,
                        arguments: device,
                      ),
                      icon: const Icon(Icons.qr_code_scanner_rounded, size: 14, color: Colors.white),
                      label: const Text(MerchantConstants.labelUpi, style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Colors.white)),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF0EA5E9),
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 0,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Schedule Package Files Tab View
  Widget _buildPackageFilesTabContent(BuildContext context, MerchantLoaded state) {
    final List<PackageFileDetailModel> allFiles = [];
    for (final group in state.selectedMerchantPackageFiles) {
      allFiles.addAll(group.filesDataList);
    }

    if (allFiles.isEmpty) {
      return _buildEmptyTabBoxContent(
        message: MerchantConstants.noPackageFilesFound,
        buttonLabel: MerchantConstants.btnAddPackageFiles,
      );
    }

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                MerchantConstants.schedulePackageFilesTitle,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF181B24)),
              ),
              ElevatedButton.icon(
                onPressed: () => _showSnackBar(
                  context,
                  'Package file upload is managed from the web portal.',
                  isError: true,
                ),
                icon: const Icon(Icons.add_rounded, size: 16, color: Colors.white),
                label: const Text(MerchantConstants.btnAddPackageFile, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1090F0),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  elevation: 0,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Column(
            children: allFiles.map((file) => _buildPackageFileCard(file)).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPackageFileCard(PackageFileDetailModel file) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFDDE0E7)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF181B24).withValues(alpha: 0.03),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: const Color(0xFFEEF7FF),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFD9EDFF)),
            ),
            child: const Icon(Icons.android_rounded, size: 22, color: Color(0xFF1090F0)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.fileName,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF181B24)),
                ),
                const SizedBox(height: 2),
                Text(
                  'Size: ${file.fileSizeInMB} MB  •  Ext: .${file.extensionType}',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF6B7385), fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.download_rounded, size: 20, color: Color(0xFF1090F0)),
            onPressed: () => _showSnackBar(
              context,
              'Download for ${file.fileName} is available from the web portal.',
              isError: true,
            ),
            tooltip: MerchantConstants.tooltipDownloadFile,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String text,
    Color iconBgColor = AppTheme.primaryBlueTint,
    Color iconColor = AppTheme.primaryBlue,
    Color textColor = AppTheme.textHeading,
    FontWeight fontWeight = FontWeight.w700,
  }) {
    return Row(
      children: [
        Container(
          width: 28,
          height: 28,
          decoration: BoxDecoration(
            color: iconBgColor,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, size: 14, color: iconColor),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            text,
            style: TextStyle(
              fontSize: 13.5,
              fontWeight: fontWeight,
              height: 1.45,
              color: textColor,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildHeaderActionBtn({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Tooltip(
      message: tooltip,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFDDE0E7)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF181B24).withValues(alpha: 0.04),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Icon(icon, size: 16, color: const Color(0xFF6B7385)),
        ),
      ),
    );
  }

  Widget _buildSubNavigationTabs(BuildContext context, MerchantLoaded state) {
    final isStoreSelected = state.selectedStore != null;
    final tabs = isStoreSelected
        ? [
            MerchantConstants.tabOverview,
            MerchantConstants.tabTerminal,
            MerchantConstants.tabScheduleParameters,
            MerchantConstants.tabScheduleConfigFiles,
            MerchantConstants.tabSchedulePackageFiles,
            MerchantConstants.tabScheduleRKI,
          ]
        : [
            MerchantConstants.tabOverview,
            MerchantConstants.tabStores,
            MerchantConstants.tabTerminal,
            MerchantConstants.tabParameters,
            MerchantConstants.tabConfigFiles,
            MerchantConstants.tabPackageFiles,
            MerchantConstants.tabRKI,
          ];

    final selectedIndex = state.selectedTab;
    _syncTabControllerWithState(state);

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const BouncingScrollPhysics(),
      child: Row(
        children: List.generate(tabs.length, (index) {
          final isSelected = index == selectedIndex;
          return InkWell(
            key: _tabHeaderKeys[index],
            onTap: () => _selectTab(index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: isSelected ? AppTheme.appAccentBlue : Colors.transparent,
                    width: 2,
                  ),
                ),
              ),
              child: Text(
                tabs[index],
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.4,
                  color: isSelected ? AppTheme.primaryBlue : AppTheme.textSecondary,
                ),
              ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildSwipeableTabContent(
    BuildContext context,
    MerchantLoaded state,
    MerchantItemModel merchant,
  ) {
    final pages = state.selectedStore != null
        ? [
            _buildOverviewTabContent(context, state, merchant),
            _buildTerminalsTabContent(context, state),
            _buildEmptyTabBoxContent(
              message: MerchantConstants.noParametersFound,
              buttonLabel: MerchantConstants.btnDesignParameters,
            ),
            _buildEmptyTabBoxContent(
              message: MerchantConstants.noConfigFilesFound,
              buttonLabel: MerchantConstants.btnAddConfigFiles,
            ),
            _buildPackageFilesTabContent(context, state),
            _buildEmptyTabBoxContent(
              message: MerchantConstants.noRkiFound,
              buttonLabel: MerchantConstants.btnAddRki,
            ),
          ]
        : [
            _buildOverviewTabContent(context, state, merchant),
            _buildStoresTabContent(context, state),
            _buildTerminalsTabContent(context, state),
            _buildEmptyTabBoxContent(
              message: MerchantConstants.noParametersFound,
              buttonLabel: MerchantConstants.btnDesignParameters,
            ),
            _buildEmptyTabBoxContent(
              message: MerchantConstants.noConfigFilesFound,
              buttonLabel: MerchantConstants.btnAddConfigFiles,
            ),
            _buildPackageFilesTabContent(context, state),
            _buildEmptyTabBoxContent(
              message: MerchantConstants.noRkiFound,
              buttonLabel: MerchantConstants.btnAddRki,
            ),
          ];

    final activeIndex = state.selectedTab.clamp(0, pages.length - 1);

    return _AutoHeightPageView(
      controller: _tabPageController,
      currentIndex: activeIndex,
      children: pages,
      onPageChanged: (index) {
        if (_isProgrammaticTabChange) return;
        context.read<MerchantCubit>().changeTab(index);
        _scrollTabHeaderIntoView(index);
      },
    );
  }

  Widget _buildEmptyTabBoxContent({
    required String message,
    required String buttonLabel,
  }) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
        decoration: BoxDecoration(
          color: const Color(0xFFF6F7F9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFC3C8D3), width: 1),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF6B7385),
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () => _showSnackBar(
                context,
                '$buttonLabel is available from the web portal.',
                isError: true,
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1090F0),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
              ),
              child: Text(
                buttonLabel,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Shared Bottom Sheet Shell matching app-wide modal style
class _SheetShell extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final bool disableClose;
  final VoidCallback? onClose;
  final Widget child;

  const _SheetShell({
    required this.icon,
    required this.title,
    this.subtitle,
    this.disableClose = false,
    this.onClose,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final maxSheetHeight = MediaQuery.sizeOf(context).height * 0.88;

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
            constraints: BoxConstraints(maxWidth: 560, maxHeight: maxSheetHeight),
            decoration: const BoxDecoration(
              color: Color(0xFFF6F7F9),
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
                          color: const Color(0xFFC3C8D3),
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
                            color: const Color(0xFF1090F0).withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(icon, color: const Color(0xFF1090F0), size: 20),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                title,
                                style: AppTheme.modalTitleStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.w700,
                                  color: AppTheme.textHeading,
                                ),
                              ),
                              if (subtitle != null && subtitle!.isNotEmpty) ...[
                                const SizedBox(height: 2),
                                Text(
                                  subtitle!,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: AppTheme.textSecondary,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: disableClose
                              ? null
                              : (onClose ?? () {
                                  FocusManager.instance.primaryFocus?.unfocus();
                                  Navigator.of(context).pop();
                                }),
                          icon: const Icon(Icons.close, size: 20, color: Color(0xFF6B7385)),
                        ),
                      ],
                    ),
                    const Divider(color: Color(0xFFDDE0E7), height: 22),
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

InputDecoration _merchantInputDecoration(
  String label, {
  IconData? prefixIcon,
  String? hintText,
  bool disabled = false,
}) {
  return InputDecoration(
    labelText: label,
    hintText: hintText,
    isDense: true,
    errorMaxLines: 2,
    prefixIcon: prefixIcon != null
        ? Icon(prefixIcon, size: 18, color: const Color(0xFF6B7385))
        : null,
    labelStyle: const TextStyle(
      color: AppTheme.textBody,
      fontSize: 13,
      fontWeight: FontWeight.w600,
    ),
    hintStyle: const TextStyle(
      color: AppTheme.textPlaceholder,
      fontSize: 12.5,
      fontWeight: FontWeight.w400,
    ),
    filled: true,
    fillColor: disabled ? AppTheme.backgroundColor : Colors.white,
    contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppTheme.borderColor, width: 1),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppTheme.borderColor, width: 1),
    ),
    disabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppTheme.borderColor, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppTheme.primaryBlueFocus, width: 1.5),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppTheme.danger, width: 1),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppTheme.danger, width: 1.5),
    ),
  );
}

// Add New Merchant Bottom Sheet (exact 8 web fields in 4x2 layout)
class _AddMerchantDialog extends StatefulWidget {
  final BuildContext parentContext;

  const _AddMerchantDialog({required this.parentContext});

  @override
  State<_AddMerchantDialog> createState() => _AddMerchantDialogState();
}

class _AddMerchantDialogState extends State<_AddMerchantDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _merchantIdController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _contactNameController = TextEditingController();
  final _maxDeviceCountController = TextEditingController();
  final _maxRkiCountController = TextEditingController();

  String? _mfaRequired;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _merchantIdController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _contactNameController.dispose();
    _maxDeviceCountController.dispose();
    _maxRkiCountController.dispose();
    super.dispose();
  }

  void _dismissKeyboardAndPop() {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop();
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(widget.parentContext);
    final cubit = widget.parentContext.read<MerchantCubit>();
    setState(() => _isSubmitting = true);

    final result = await cubit.createNewMerchant(
      name: _nameController.text.trim(),
      email: _emailController.text.trim(),
      phone: _phoneController.text.trim(),
      merchantGivenId: _merchantIdController.text.trim(),
      contactName: _contactNameController.text.trim(),
      isOtpRequired: _mfaRequired ?? 'FALSE',
      maxDeviceCount: _maxDeviceCountController.text.trim(),
      maxRkiCount: _maxRkiCountController.text.trim(),
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result.success) {
      Navigator.of(context).pop();
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(result.message),
        backgroundColor: result.success ? const Color(0xFF10B981) : const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _SheetShell(
      icon: Icons.storefront_rounded,
      title: MerchantConstants.addMerchantTitle,
      subtitle: MerchantConstants.addMerchantSubtitle,
      disableClose: _isSubmitting,
      onClose: _dismissKeyboardAndPop,
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.disabled,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row 1: Merchant Name * | Merchant Id *
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _nameController,
                    textCapitalization: TextCapitalization.words,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                    decoration: _merchantInputDecoration(
                      MerchantConstants.labelMerchantNameInput,
                      prefixIcon: Icons.storefront_outlined,
                      hintText: MerchantConstants.hintMerchantName,
                    ),
                    validator: (val) =>
                        (val == null || val.trim().isEmpty) ? 'Merchant name is required' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _merchantIdController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(15),
                    ],
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                    decoration: _merchantInputDecoration(
                      MerchantConstants.labelMerchantIdInput,
                      prefixIcon: Icons.badge_outlined,
                      hintText: MerchantConstants.hintMerchantId,
                    ),
                    validator: (val) {
                      final trimmed = val?.trim() ?? '';
                      if (trimmed.length != 15 || !RegExp(r'^\d{15}$').hasMatch(trimmed)) {
                        return MerchantConstants.errMerchantIdLength;
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Row 2: Merchant Email * | Merchant Phone *
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                    decoration: _merchantInputDecoration(
                      MerchantConstants.labelMerchantEmailInput,
                      prefixIcon: Icons.email_outlined,
                      hintText: MerchantConstants.hintMerchantEmail,
                    ),
                    validator: (val) {
                      final trimmed = val?.trim() ?? '';
                      if (trimmed.isEmpty) return 'Email is required';
                      if (!RegExp(r'^[\w\-.]+@([\w-]+\.)+[\w-]{2,}$').hasMatch(trimmed)) {
                        return 'Enter valid email address';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                    decoration: _merchantInputDecoration(
                      MerchantConstants.labelMerchantPhoneInput,
                      prefixIcon: Icons.phone_outlined,
                      hintText: MerchantConstants.hintMerchantPhone,
                    ),
                    validator: (val) {
                      final trimmed = val?.trim() ?? '';
                      if (trimmed.length != 10 || !RegExp(r'^\d{10}$').hasMatch(trimmed)) {
                        return 'Phone must be 10 digits';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Row 3: Contact Name * | MFA Required *
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _contactNameController,
                    textCapitalization: TextCapitalization.words,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                    decoration: _merchantInputDecoration(
                      MerchantConstants.labelContactNameInput,
                      prefixIcon: Icons.person_outline_rounded,
                      hintText: MerchantConstants.hintContactName,
                    ),
                    validator: (val) =>
                        (val == null || val.trim().isEmpty) ? 'Contact name is required' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _mfaRequired,
                    isExpanded: true,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: Color(0xFF181B24),
                    ),
                    decoration: _merchantInputDecoration(
                      MerchantConstants.labelMfaRequiredInput,
                      prefixIcon: Icons.verified_user_outlined,
                      hintText: MerchantConstants.hintSelectMfa,
                    ),
                    borderRadius: BorderRadius.circular(12),
                    items: const [
                      DropdownMenuItem(value: 'TRUE', child: Text('YES')),
                      DropdownMenuItem(value: 'FALSE', child: Text('NO')),
                    ],
                    onChanged: (val) => setState(() => _mfaRequired = val),
                    validator: (val) =>
                        (val == null || val.isEmpty) ? 'Select MFA option' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Row 4: Max Device Count * | Max RKI Count *
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _maxDeviceCountController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                    decoration: _merchantInputDecoration(
                      MerchantConstants.labelMaxDeviceCountInput,
                      prefixIcon: Icons.devices_outlined,
                      hintText: MerchantConstants.hintMaxDeviceCount,
                    ),
                    validator: (val) {
                      final trimmed = val?.trim() ?? '';
                      final parsed = int.tryParse(trimmed);
                      if (parsed == null || parsed <= 0) {
                        return 'Enter valid device limit';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _maxRkiCountController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                    decoration: _merchantInputDecoration(
                      MerchantConstants.labelMaxRkiCountInput,
                      prefixIcon: Icons.vpn_key_outlined,
                      hintText: MerchantConstants.hintMaxRkiCount,
                    ),
                    validator: (val) {
                      final trimmed = val?.trim() ?? '';
                      final parsed = int.tryParse(trimmed);
                      if (parsed == null || parsed < 0) {
                        return 'Enter valid RKI limit';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            // Action Buttons
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: _isSubmitting ? null : _dismissKeyboardAndPop,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF3E4453),
                    side: const BorderSide(color: Color(0xFFC3C8D3)),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text(
                    MerchantConstants.btnCancel,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1090F0),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: _isSubmitting
                      ? const CustomDualRingLoader(size: 20, onDarkBackground: true)
                      : const Text(
                          MerchantConstants.btnSubmit,
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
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

// Edit Merchant Bottom Sheet (exact 5 web fields: Name & ID disabled, Phone, Contact Name, MFA Required)
class _EditMerchantDialog extends StatefulWidget {
  final BuildContext parentContext;
  final MerchantItemModel merchant;

  const _EditMerchantDialog({
    required this.parentContext,
    required this.merchant,
  });

  @override
  State<_EditMerchantDialog> createState() => _EditMerchantDialogState();
}

class _EditMerchantDialogState extends State<_EditMerchantDialog> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _merchantIdController;
  late final TextEditingController _phoneController;
  late final TextEditingController _contactNameController;
  late String _mfaRequired;
  late final String _initialPhone;
  late final String _initialContactName;
  late final String _initialMfa;
  bool _hasChanges = false;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final m = widget.merchant;
    _nameController = TextEditingController(text: m.name);
    _merchantIdController = TextEditingController(text: m.merchantGivenId);
    _phoneController = TextEditingController(text: m.phone);
    _contactNameController = TextEditingController(text: m.contactName);
    _mfaRequired = m.isOtpRequired ? 'true' : 'false';

    _initialPhone = _phoneController.text;
    _initialContactName = _contactNameController.text;
    _initialMfa = _mfaRequired;

    _phoneController.addListener(_onChanged);
    _contactNameController.addListener(_onChanged);
  }

  void _onChanged() {
    final changed = _phoneController.text != _initialPhone ||
        _contactNameController.text != _initialContactName ||
        _mfaRequired != _initialMfa;
    if (changed != _hasChanges) {
      setState(() => _hasChanges = changed);
    }
  }

  @override
  void dispose() {
    _phoneController.removeListener(_onChanged);
    _contactNameController.removeListener(_onChanged);
    _nameController.dispose();
    _merchantIdController.dispose();
    _phoneController.dispose();
    _contactNameController.dispose();
    super.dispose();
  }

  void _dismissKeyboardAndPop() {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop();
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(widget.parentContext);
    final cubit = widget.parentContext.read<MerchantCubit>();
    setState(() => _isSubmitting = true);

    final result = await cubit.updateMerchantDetails(
      id: widget.merchant.id,
      phone: _phoneController.text.trim(),
      contactName: _contactNameController.text.trim(),
      isOtpRequired: _mfaRequired.toUpperCase(),
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);
    if (result.success) {
      Navigator.of(context).pop();
    }
    messenger.showSnackBar(
      SnackBar(
        content: Text(result.message),
        backgroundColor: result.success ? const Color(0xFF10B981) : const Color(0xFFEF4444),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final canSubmit = !_isSubmitting && _hasChanges;

    return _SheetShell(
      icon: Icons.edit_rounded,
      title: MerchantConstants.editMerchantTitle,
      subtitle: MerchantConstants.editMerchantSubtitle,
      disableClose: _isSubmitting,
      onClose: _dismissKeyboardAndPop,
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.disabled,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Row 1: Merchant Name (disabled) | Merchant Id (disabled)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _nameController,
                    enabled: false,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF6B7385)),
                    decoration: _merchantInputDecoration(
                      MerchantConstants.labelMerchantNameReadOnly,
                      prefixIcon: Icons.storefront_outlined,
                      disabled: true,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _merchantIdController,
                    enabled: false,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF6B7385)),
                    decoration: _merchantInputDecoration(
                      MerchantConstants.labelMerchantIdReadOnly,
                      prefixIcon: Icons.badge_outlined,
                      disabled: true,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Row 2: Merchant Phone * | Contact Name *
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _phoneController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                    decoration: _merchantInputDecoration(
                      MerchantConstants.labelMerchantPhoneInput,
                      prefixIcon: Icons.phone_outlined,
                      hintText: MerchantConstants.hintMerchantPhone,
                    ),
                    validator: (val) {
                      final trimmed = val?.trim() ?? '';
                      if (trimmed.length != 10 || !RegExp(r'^\d{10}$').hasMatch(trimmed)) {
                        return 'Phone must be 10 digits';
                      }
                      return null;
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _contactNameController,
                    textCapitalization: TextCapitalization.words,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                    decoration: _merchantInputDecoration(
                      MerchantConstants.labelContactNameInput,
                      prefixIcon: Icons.person_outline_rounded,
                      hintText: MerchantConstants.hintContactName,
                    ),
                    validator: (val) =>
                        (val == null || val.trim().isEmpty) ? 'Contact name is required' : null,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            // Row 3: MFA Required * (full width)
            DropdownButtonFormField<String>(
              initialValue: _mfaRequired,
              isExpanded: true,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: Color(0xFF181B24),
              ),
              decoration: _merchantInputDecoration(
                MerchantConstants.labelMfaRequiredInput,
                prefixIcon: Icons.verified_user_outlined,
                hintText: MerchantConstants.hintSelectMfa,
              ),
              borderRadius: BorderRadius.circular(12),
              items: const [
                DropdownMenuItem(value: 'true', child: Text('YES')),
                DropdownMenuItem(value: 'false', child: Text('NO')),
              ],
              onChanged: (val) {
                if (val == null) return;
                _mfaRequired = val;
                _onChanged();
              },
              validator: (val) =>
                  (val == null || val.isEmpty) ? 'Select MFA option' : null,
            ),
            const SizedBox(height: 18),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: _isSubmitting ? null : _dismissKeyboardAndPop,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF3E4453),
                    side: const BorderSide(color: Color(0xFFC3C8D3)),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text(
                    MerchantConstants.btnCancel,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: canSubmit ? _submit : null,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1090F0),
                    foregroundColor: Colors.white,
                    disabledBackgroundColor: const Color(0xFF93C5FD),
                    disabledForegroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: _isSubmitting
                      ? const CustomDualRingLoader(size: 20, onDarkBackground: true)
                      : const Text(
                          MerchantConstants.btnSubmit,
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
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

// Upload Merchants Bottom Sheet (matching web Excel bulk upload dialog)
class _UploadMerchantsDialog extends StatefulWidget {
  const _UploadMerchantsDialog();

  @override
  State<_UploadMerchantsDialog> createState() => _UploadMerchantsDialogState();
}

class _UploadMerchantsDialogState extends State<_UploadMerchantsDialog> {
  String? _selectedFileName;
  String? _errorMessage;

  Future<void> _pickFile() async {
    try {
      final picked = await FilePicker.pickFile(
        type: FileType.custom,
        allowedExtensions: const ['xlsx'],
      );
      if (picked == null) return;
      if (!picked.name.toLowerCase().endsWith('.xlsx')) {
        setState(() => _errorMessage = 'Please select an Excel workbook (.xlsx) file.');
        return;
      }
      setState(() {
        _selectedFileName = picked.name;
        _errorMessage = null;
      });
    } catch (e) {
      setState(() => _errorMessage = 'Could not open file picker: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SheetShell(
      icon: Icons.cloud_upload_rounded,
      title: MerchantConstants.uploadMerchantsTitle,
      subtitle: MerchantConstants.uploadMerchantsSubtitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            onTap: _pickFile,
            borderRadius: BorderRadius.circular(14),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 16),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _selectedFileName != null ? const Color(0xFF1090F0) : const Color(0xFFC3C8D3),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    _selectedFileName != null
                        ? Icons.description_rounded
                        : Icons.cloud_upload_outlined,
                    size: 36,
                    color: const Color(0xFF1090F0),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _selectedFileName ?? 'Tap to browse file',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 13.5,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF2A2F3B),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _selectedFileName != null
                        ? 'Tap to change file'
                        : 'Excel workbook (.xlsx) only',
                    style: const TextStyle(fontSize: 11.5, color: Color(0xFF6B7385)),
                  ),
                ],
              ),
            ),
          ),
          if (_selectedFileName != null) ...[
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => setState(() => _selectedFileName = null),
                icon: const Icon(Icons.close_rounded, size: 16),
                label: const Text('Remove file', style: TextStyle(fontSize: 12)),
              ),
            ),
          ],
          if (_errorMessage != null) ...[
            const SizedBox(height: 10),
            Text(
              _errorMessage!,
              style: const TextStyle(fontSize: 12, color: Color(0xFFDC2626), fontWeight: FontWeight.w500),
            ),
          ],
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: () => Navigator.of(context).pop(),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF3E4453),
                  side: const BorderSide(color: Color(0xFFC3C8D3)),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text(
                  MerchantConstants.btnCancel,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: _selectedFileName == null
                    ? null
                    : () {
                        setState(
                          () => _errorMessage =
                              'Bulk Excel parsing is not enabled on mobile yet. Please complete upload on the web portal.',
                        );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1090F0),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: const Color(0xFF93C5FD),
                  disabledForegroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text(
                  MerchantConstants.btnUpload,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Change Device Limit Bottom Sheet
class _ChangeDeviceLimitDialog extends StatefulWidget {
  final BuildContext parentContext;
  final MerchantItemModel merchant;

  const _ChangeDeviceLimitDialog({
    required this.parentContext,
    required this.merchant,
  });

  @override
  State<_ChangeDeviceLimitDialog> createState() => _ChangeDeviceLimitDialogState();
}

class _ChangeDeviceLimitDialogState extends State<_ChangeDeviceLimitDialog> {
  late TextEditingController _limitController;
  String? _errorMessage;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _limitController = TextEditingController(
      text: widget.merchant.maxDeviceCount.toString(),
    );
  }

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  void _dismissKeyboardAndPop() {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop();
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();

    final inputVal = int.tryParse(_limitController.text.trim());
    if (inputVal == null || inputVal <= 0) {
      setState(() => _errorMessage = 'Please enter a valid positive limit.');
      return;
    }

    final messenger = ScaffoldMessenger.of(widget.parentContext);
    final cubit = widget.parentContext.read<MerchantCubit>();
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final result = await cubit.changeMaxDeviceLimit(
      merchantId: widget.merchant.id,
      requestedLimit: inputVal,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result.success) {
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } else {
      setState(() => _errorMessage = result.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final merchantGivenIdStr = widget.merchant.merchantGivenId.isNotEmpty
        ? widget.merchant.merchantGivenId
        : (widget.merchant.id.isNotEmpty ? widget.merchant.id : '-');

    return _SheetShell(
      icon: Icons.speed_rounded,
      title: MerchantConstants.changeDeviceLimitTitle,
      subtitle: '${widget.merchant.name} (ID: $merchantGivenIdStr)',
      disableClose: _isSubmitting,
      onClose: _dismissKeyboardAndPop,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFDDE0E7)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        MerchantConstants.labelActiveDevicesNow,
                        style: TextStyle(fontSize: 11, color: Color(0xFF6B7385), fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.merchant.currentDeviceCount}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF181B24)),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: const Color(0xFFDDE0E7)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Current limit:',
                        style: TextStyle(fontSize: 11, color: Color(0xFF6B7385), fontWeight: FontWeight.w500),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.merchant.maxDeviceCount}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF181B24)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          if (_errorMessage != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFCA5A5)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline_rounded, size: 16, color: Color(0xFFDC2626)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(fontSize: 12, color: Color(0xFFDC2626), fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],

          TextField(
            controller: _limitController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(fontSize: 13, color: Color(0xFF181B24), fontWeight: FontWeight.w500),
            decoration: _merchantInputDecoration(
              MerchantConstants.labelNewDeviceLimit,
              prefixIcon: Icons.edit_rounded,
            ),
          ),
          const SizedBox(height: 18),

          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: _isSubmitting ? null : _dismissKeyboardAndPop,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF3E4453),
                  side: const BorderSide(color: Color(0xFFC3C8D3)),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text(
                  MerchantConstants.btnCancel,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1090F0),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: _isSubmitting
                    ? const CustomDualRingLoader(size: 20, onDarkBackground: true)
                    : const Text(
                        MerchantConstants.btnSaveLimit,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Update Max RKI Count Bottom Sheet (matching web dialog)
class _UpdateMaxRkiDialog extends StatefulWidget {
  final BuildContext parentContext;
  final MerchantItemModel merchant;

  const _UpdateMaxRkiDialog({
    required this.parentContext,
    required this.merchant,
  });

  @override
  State<_UpdateMaxRkiDialog> createState() => _UpdateMaxRkiDialogState();
}

class _UpdateMaxRkiDialogState extends State<_UpdateMaxRkiDialog> {
  late final TextEditingController _currentController;
  late final TextEditingController _newController;
  String? _errorMessage;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _currentController = TextEditingController(text: widget.merchant.maxRkiCount.toString());
    _newController = TextEditingController(text: widget.merchant.maxRkiCount.toString());
  }

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    super.dispose();
  }

  void _dismissKeyboardAndPop() {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop();
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    final inputVal = int.tryParse(_newController.text.trim());
    if (inputVal == null || inputVal < 0) {
      setState(() => _errorMessage = 'Please enter a valid RKI limit.');
      return;
    }

    final messenger = ScaffoldMessenger.of(widget.parentContext);
    final cubit = widget.parentContext.read<MerchantCubit>();
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final result = await cubit.changeMaxRkiLimit(
      merchantId: widget.merchant.id,
      requestedLimit: inputVal,
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result.success) {
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } else {
      setState(() => _errorMessage = result.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SheetShell(
      icon: Icons.vpn_key_outlined,
      title: MerchantConstants.updateMaxRkiTitle,
      subtitle: widget.merchant.name,
      disableClose: _isSubmitting,
      onClose: _dismissKeyboardAndPop,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_errorMessage != null) ...[
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xFFFEF2F2),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFFCA5A5)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.error_outline_rounded, size: 16, color: Color(0xFFDC2626)),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      _errorMessage!,
                      style: const TextStyle(fontSize: 12, color: Color(0xFFDC2626), fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 14),
          ],
          TextField(
            controller: _currentController,
            enabled: false,
            style: const TextStyle(fontSize: 13, color: Color(0xFF6B7385)),
            decoration: _merchantInputDecoration(
              MerchantConstants.labelCurrentMaxRkiCount,
              prefixIcon: Icons.vpn_key_outlined,
              disabled: true,
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _newController,
            keyboardType: TextInputType.number,
            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
            style: const TextStyle(fontSize: 13, color: Color(0xFF181B24), fontWeight: FontWeight.w500),
            decoration: _merchantInputDecoration(
              MerchantConstants.labelNewMaxRkiCount,
              prefixIcon: Icons.edit_rounded,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              OutlinedButton(
                onPressed: _isSubmitting ? null : _dismissKeyboardAndPop,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF3E4453),
                  side: const BorderSide(color: Color(0xFFC3C8D3)),
                  padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: const Text(
                  MerchantConstants.btnCancel,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(width: 10),
              ElevatedButton(
                onPressed: _isSubmitting ? null : _submit,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF1090F0),
                  foregroundColor: Colors.white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                ),
                child: _isSubmitting
                    ? const CustomDualRingLoader(size: 20, onDarkBackground: true)
                    : const Text(
                        MerchantConstants.btnSubmit,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                      ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// Add Store Bottom Sheet
class _AddStoreDialog extends StatefulWidget {
  final BuildContext parentContext;
  final MerchantItemModel merchant;

  const _AddStoreDialog({
    required this.parentContext,
    required this.merchant,
  });

  @override
  State<_AddStoreDialog> createState() => _AddStoreDialogState();
}

class _AddStoreDialogState extends State<_AddStoreDialog> {
  final _formKey = GlobalKey<FormState>();
  final _storeNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _contactNameController = TextEditingController();
  final _contactNumberController = TextEditingController();
  final _areaController = TextEditingController();
  final _pinCodeController = TextEditingController();
  final _stateController = TextEditingController();
  final _localityController = TextEditingController();
  final _heartBeatIntervalController = TextEditingController();
  final _maxDeviceCountController = TextEditingController();

  String? _errorMessage;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _storeNameController.dispose();
    _emailController.dispose();
    _contactNameController.dispose();
    _contactNumberController.dispose();
    _areaController.dispose();
    _pinCodeController.dispose();
    _stateController.dispose();
    _localityController.dispose();
    _heartBeatIntervalController.dispose();
    _maxDeviceCountController.dispose();
    super.dispose();
  }

  void _dismissKeyboardAndPop() {
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop();
  }

  Future<void> _submit() async {
    FocusManager.instance.primaryFocus?.unfocus();
    if (!_formKey.currentState!.validate()) return;

    final messenger = ScaffoldMessenger.of(widget.parentContext);
    final cubit = widget.parentContext.read<MerchantCubit>();
    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final result = await cubit.createNewStore(
      name: _storeNameController.text.trim(),
      contactEmail: _emailController.text.trim(),
      contactPhone: _contactNumberController.text.trim(),
      contactName: _contactNameController.text.trim(),
      merchantId: widget.merchant.id,
      merchantName: widget.merchant.name,
      area: _areaController.text.trim(),
      pinCode: _pinCodeController.text.trim(),
      state: _stateController.text.trim(),
      locality: _localityController.text.trim(),
      heartBeatTimeInterval: _heartBeatIntervalController.text.trim().isNotEmpty
          ? _heartBeatIntervalController.text.trim()
          : '1',
      maxDeviceCount: _maxDeviceCountController.text.trim().isNotEmpty
          ? _maxDeviceCountController.text.trim()
          : '10',
    );

    if (!mounted) return;
    setState(() => _isSubmitting = false);

    if (result.success) {
      Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: const Color(0xFF10B981),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
    } else {
      setState(() => _errorMessage = result.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return _SheetShell(
      icon: Icons.storefront_rounded,
      title: 'Add Store',
      subtitle: 'Enter store details under ${widget.merchant.name}',
      disableClose: _isSubmitting,
      onClose: _dismissKeyboardAndPop,
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.disabled,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_errorMessage != null) ...[
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: const Color(0xFFFEF2F2),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFFFCA5A5)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.error_outline_rounded, size: 16, color: Color(0xFFDC2626)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _errorMessage!,
                        style: const TextStyle(fontSize: 12, color: Color(0xFFDC2626), fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
            ],

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _storeNameController,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                    decoration: _merchantInputDecoration(
                      'Store Name *',
                      prefixIcon: Icons.storefront_outlined,
                    ),
                    validator: (val) =>
                        (val == null || val.trim().isEmpty) ? 'Store Name is required' : null,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                    decoration: _merchantInputDecoration(
                      'Email',
                      prefixIcon: Icons.email_outlined,
                    ),
                    validator: (val) {
                      final trimmed = val?.trim() ?? '';
                      if (trimmed.isNotEmpty &&
                          !RegExp(r'^[\w\-.]+@([\w-]+\.)+[\w-]{2,}$').hasMatch(trimmed)) {
                        return 'Enter valid email';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _contactNameController,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                    decoration: _merchantInputDecoration(
                      'Contact Name',
                      prefixIcon: Icons.person_outline_rounded,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _contactNumberController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(10),
                    ],
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                    decoration: _merchantInputDecoration(
                      'Contact Number',
                      prefixIcon: Icons.phone_outlined,
                    ),
                    validator: (val) {
                      final trimmed = val?.trim() ?? '';
                      if (trimmed.isNotEmpty && trimmed.length != 10) {
                        return 'Enter 10-digit number';
                      }
                      return null;
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _areaController,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                    decoration: _merchantInputDecoration(
                      'Area',
                      prefixIcon: Icons.location_on_outlined,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _pinCodeController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                      LengthLimitingTextInputFormatter(6),
                    ],
                    style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                    decoration: _merchantInputDecoration(
                      'Pin Code',
                      prefixIcon: Icons.pin_drop_outlined,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _stateController,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                    decoration: _merchantInputDecoration(
                      'State',
                      prefixIcon: Icons.map_outlined,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _localityController,
                    style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                    decoration: _merchantInputDecoration(
                      'Locality',
                      prefixIcon: Icons.near_me_outlined,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),

            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextFormField(
                    controller: _heartBeatIntervalController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                    decoration: _merchantInputDecoration(
                      'Heart Beat Interval',
                      prefixIcon: Icons.timer_outlined,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextFormField(
                    controller: _maxDeviceCountController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    style: const TextStyle(fontSize: 13, color: Color(0xFF181B24)),
                    decoration: _merchantInputDecoration(
                      'Max Device Count',
                      prefixIcon: Icons.devices_outlined,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),

            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(
                  onPressed: _isSubmitting ? null : _dismissKeyboardAndPop,
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF3E4453),
                    side: const BorderSide(color: Color(0xFFC3C8D3)),
                    padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 11),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: const Text(
                    MerchantConstants.btnCancel,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                ),
                const SizedBox(width: 10),
                ElevatedButton(
                  onPressed: _isSubmitting ? null : _submit,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1090F0),
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 11),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                  ),
                  child: _isSubmitting
                      ? const CustomDualRingLoader(size: 20, onDarkBackground: true)
                      : const Text(
                          MerchantConstants.btnSubmit,
                          style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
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

/// Horizontally swipeable PageView that automatically adapts its height
/// to the currently active page so it fits smoothly inside a vertical ScrollView.
class _AutoHeightPageView extends StatefulWidget {
  final PageController controller;
  final int currentIndex;
  final List<Widget> children;
  final ValueChanged<int> onPageChanged;

  const _AutoHeightPageView({
    required this.controller,
    required this.currentIndex,
    required this.children,
    required this.onPageChanged,
  });

  @override
  State<_AutoHeightPageView> createState() => _AutoHeightPageViewState();
}

class _AutoHeightPageViewState extends State<_AutoHeightPageView> {
  final Map<int, double> _heights = {};

  double get _activeHeight {
    final safeIndex = widget.currentIndex.clamp(0, widget.children.length - 1);
    return _heights[safeIndex] ?? _heights.values.firstOrNull ?? 260;
  }

  void _updateHeight(int index, double height) {
    if (height <= 0) return;
    final prev = _heights[index];
    if (prev == null || (prev - height).abs() > 1.0) {
      if (!mounted) return;
      setState(() => _heights[index] = height);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOutCubic,
        height: _activeHeight,
        child: PageView.builder(
          controller: widget.controller,
          physics: const BouncingScrollPhysics(),
          itemCount: widget.children.length,
          onPageChanged: widget.onPageChanged,
          itemBuilder: (context, index) {
            return OverflowBox(
              minHeight: 0,
              maxHeight: double.infinity,
              alignment: Alignment.topCenter,
              child: _SizeReportingWidget(
                onSizeChanged: (size) => _updateHeight(index, size.height),
                child: widget.children[index],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _SizeReportingWidget extends StatefulWidget {
  final Widget child;
  final ValueChanged<Size> onSizeChanged;

  const _SizeReportingWidget({
    required this.child,
    required this.onSizeChanged,
  });

  @override
  State<_SizeReportingWidget> createState() => _SizeReportingWidgetState();
}

class _SizeReportingWidgetState extends State<_SizeReportingWidget> {
  Size? _lastSize;

  @override
  void initState() {
    super.initState();
    _scheduleMeasure();
  }

  @override
  void didUpdateWidget(covariant _SizeReportingWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    _scheduleMeasure();
  }

  void _scheduleMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final renderObject = context.findRenderObject();
      if (renderObject is RenderBox && renderObject.hasSize) {
        final newSize = renderObject.size;
        if (_lastSize != newSize) {
          _lastSize = newSize;
          widget.onSizeChanged(newSize);
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
