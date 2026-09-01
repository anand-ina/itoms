import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../core/network/api_client.dart';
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

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _formatDate(int timestamp) {
    if (timestamp <= 0) return '-';
    final dt = DateTime.fromMillisecondsSinceEpoch(timestamp);
    return '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}/${dt.year}, ${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}:${dt.second.toString().padLeft(2, '0')}';
  }

  void _showAddMerchantDialog(BuildContext context) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => _AddMerchantDialog(parentContext: context),
    );
  }

  void _showChangeDeviceLimitDialog(BuildContext context, MerchantItemModel merchant) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => _ChangeDeviceLimitDialog(
        parentContext: context,
        merchant: merchant,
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
          // Breadcrumb Header
          const Text(
            MerchantConstants.pageTitle,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 4),
          const Text(
            MerchantConstants.breadcrumb,
            style: TextStyle(
              fontSize: 12,
              color: Color(0xFF64748B),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 24),

          BlocBuilder<MerchantCubit, MerchantState>(
            builder: (context, state) {
              if (state is MerchantLoading) {
                return const Padding(
                  padding: EdgeInsets.symmetric(vertical: 80),
                  child: Center(
                    child: CircularProgressIndicator(color: Color(0xFF2563EB)),
                  ),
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

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
           Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                MerchantConstants.merchantsHeader,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              Row(
                children: [
                  InkWell(
                    onTap: () => _showAddMerchantDialog(context),
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      width: 32,
                      height: 32,
                      decoration: const BoxDecoration(
                        color: Color(0xFFEFF6FF),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(Icons.add_rounded, size: 18, color: Color(0xFF2563EB)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    width: 32,
                    height: 32,
                    decoration: const BoxDecoration(
                      color: Color(0xFFEFF6FF),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(Icons.cloud_upload_rounded, size: 16, color: Color(0xFF2563EB)),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 16),

           TextField(
            controller: _searchController,
            onChanged: (val) => context.read<MerchantCubit>().searchMerchants(val),
            decoration: InputDecoration(
              hintText: MerchantConstants.searchPlaceholder,
              hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
              prefixIcon: const Icon(Icons.search_rounded, size: 18, color: Color(0xFF94A3B8)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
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
                borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Expandable Merchant List inside scrollable container
          ConstrainedBox(
            constraints: const BoxConstraints(maxHeight: 220),
            child: filtered.isEmpty
                ? const Padding(
                    padding: EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text(
                        MerchantConstants.noMerchantsFound,
                        style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                      ),
                    ),
                  )
                : ListView.separated(
                    shrinkWrap: true,
                    itemCount: filtered.length,
                    separatorBuilder: (context, index) => const SizedBox(height: 8),
                    itemBuilder: (context, index) {
                      final merchant = filtered[index];
                      final isSelected = state.selectedMerchant?.id == merchant.id;
                      final isExpanded = state.expandedMerchantIds.contains(merchant.id);

                      return _buildMerchantTile(context, merchant, isSelected, isExpanded, state);
                    },
                  ),
          ),
        ],
      ),
    );
  }

   Widget _buildMerchantTile(
    BuildContext context,
    MerchantItemModel merchant,
    bool isSelected,
    bool isExpanded,
    MerchantLoaded state,
  ) {
    final stores = isSelected ? state.selectedMerchantStores : <StoreItemModel>[];

    return Container(
      decoration: BoxDecoration(
        color: isSelected ? const Color(0xFFEBF5FF) : const Color(0xFFF8FAFC),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isSelected ? const Color(0xFFBFDBFE) : const Color(0xFFE2E8F0),
        ),
      ),
      child: Column(
        children: [
          InkWell(
            onTap: () => context.read<MerchantCubit>().toggleMerchantExpansion(merchant.id),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      merchant.name,
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: isSelected ? FontWeight.bold : FontWeight.w600,
                        color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF1E293B),
                      ),
                    ),
                  ),
                  Icon(
                    isExpanded ? Icons.keyboard_arrow_up_rounded : Icons.keyboard_arrow_down_rounded,
                    size: 20,
                    color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF64748B),
                  ),
                ],
              ),
            ),
          ),

           if (isExpanded) ...[
            const Divider(height: 1, color: Color(0xFFE2E8F0)),
            if (stores.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Text(
                  MerchantConstants.noStoresFound,
                  style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
                ),
              )
            else
              Padding(
                padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12, top: 8),
                child: Column(
                  children: stores.map((store) {
                    final isStoreSelected = state.selectedStore?.id == store.id;
                    return InkWell(
                      onTap: () => context.read<MerchantCubit>().selectStore(store),
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 8),
                        child: Row(
                          children: [
                            Icon(
                              Icons.storefront_rounded,
                              size: 14,
                              color: isStoreSelected ? const Color(0xFF2563EB) : const Color(0xFF64748B),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                store.name,
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: isStoreSelected ? FontWeight.bold : FontWeight.w500,
                                  color: isStoreSelected ? const Color(0xFF2563EB) : const Color(0xFF475569),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
          ],
        ],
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
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Center(
          child: CircularProgressIndicator(color: Color(0xFF2563EB)),
        ),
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
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Text(
          MerchantConstants.selectMerchantPrompt,
          style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
        ),
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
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
                colors: [Color(0xFFF8FAFC), Color(0xFFEFF6FF)],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              border: Border(
                bottom: BorderSide(color: const Color(0xFF2563EB).withValues(alpha: 0.1)),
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
                      colors: [Color(0xFFEFF6FF), Color(0xFFDBEAFE)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFBFDBFE), width: 1.5),
                    boxShadow: [
                      BoxShadow(
                        color: const Color(0xFF2563EB).withValues(alpha: 0.12),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: const Icon(Icons.storefront_rounded, size: 28, color: Color(0xFF2563EB)),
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
                              fontSize: 12,
                              color: Color(0xFF64748B),
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.3,
                            ),
                          ),
                          const SizedBox(width: 8),
                          // Premium Status Indicator Badge with White Dot
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
                            decoration: BoxDecoration(
                              color: const Color(0xFF2563EB),
                              borderRadius: BorderRadius.circular(14),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF2563EB).withValues(alpha: 0.3),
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
                                const Text(
                                  'ON',
                                  style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        merchant.name,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                          letterSpacing: -0.3,
                        ),
                      ),
                    ],
                  ),
                ),

                // Utility Action Icon Buttons in Stylish White Containers
                 Column(
                  children: [
                    _buildHeaderActionBtn(
                      icon: Icons.image_outlined,
                      tooltip: MerchantConstants.tooltipViewAssets,
                      onTap: () {},
                    ),
                    const SizedBox( height: 8),
                    _buildHeaderActionBtn(
                      icon: Icons.copy_rounded,
                      tooltip: MerchantConstants.tooltipCopyId,
                      onTap: () {},
                    ),

                  ],
                ),
                 SizedBox(height: 10,),
                 Padding(
                   padding: const EdgeInsets.all(8.0),
                   child: Column(
                    children: [

                      _buildHeaderActionBtn(
                        icon: Icons.build_rounded,
                        tooltip: MerchantConstants.tooltipConfigure,
                        onTap: () {},
                      ),
                      const SizedBox(  height: 8),
                      _buildHeaderActionBtn(
                        icon: Icons.remove_red_eye_outlined,
                        tooltip: MerchantConstants.tooltipQuickView,
                        onTap: () {},
                      ),
                    ],
                                   ),
                 ),
              ],
            ),
          ),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),

           _buildSubNavigationTabs(context, state),
          const Divider(height: 1, color: Color(0xFFE2E8F0)),

          if (state.selectedStore != null) ...[
            // Store Selected Sub-tabs: Overview, Terminal, Schedule Parameters, Schedule Config Files, Schedule Package Files, Schedule RKI
            if (state.selectedTab == 1) ...[
              _buildTerminalsTabContent(context, state),
            ] else if (state.selectedTab == 2) ...[
              _buildEmptyTabBoxContent(
                message: MerchantConstants.noParametersFound,
                buttonLabel: MerchantConstants.btnDesignParameters,
              ),
            ] else if (state.selectedTab == 3) ...[
              _buildEmptyTabBoxContent(
                message: MerchantConstants.noConfigFilesFound,
                buttonLabel: MerchantConstants.btnAddConfigFiles,
              ),
            ] else if (state.selectedTab == 4) ...[
              _buildPackageFilesTabContent(context, state),
            ] else if (state.selectedTab == 5) ...[
              _buildEmptyTabBoxContent(
                message: MerchantConstants.noRkiFound,
                buttonLabel: MerchantConstants.btnAddRki,
              ),
            ] else ...[
              _buildOverviewTabContent(context, state, merchant),
            ],
          ] else ...[
            // Merchant Selected Sub-tabs: Overview, Stores, Terminal, Parameters, Config Files, Package Files, RKI
            if (state.selectedTab == 1) ...[
              _buildStoresTabContent(context, state),
            ] else if (state.selectedTab == 2) ...[
              _buildTerminalsTabContent(context, state),
            ] else if (state.selectedTab == 3) ...[
              _buildEmptyTabBoxContent(
                message: MerchantConstants.noParametersFound,
                buttonLabel: MerchantConstants.btnDesignParameters,
              ),
            ] else if (state.selectedTab == 4) ...[
              _buildEmptyTabBoxContent(
                message: MerchantConstants.noConfigFilesFound,
                buttonLabel: MerchantConstants.btnAddConfigFiles,
              ),
            ] else if (state.selectedTab == 5) ...[
              _buildPackageFilesTabContent(context, state),
            ] else if (state.selectedTab == 6) ...[
              _buildEmptyTabBoxContent(
                message: MerchantConstants.noRkiFound,
                buttonLabel: MerchantConstants.btnAddRki,
              ),
            ] else ...[
              _buildOverviewTabContent(context, state, merchant),
            ],
          ],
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
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF0F172A),
                ),
              ),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEFF6FF),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.edit_rounded, size: 16, color: Color(0xFF2563EB)),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFEF2F2),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: const Icon(Icons.delete_outline_rounded, size: 16, color: Color(0xFFEF4444)),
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
                    '${MerchantConstants.labelMaxDeviceCount}: ${merchant.maxDeviceCount > 0 ? merchant.maxDeviceCount : 100}',
                    style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                  ),
                  const SizedBox(width: 6),
                  const Icon(Icons.edit_rounded, size: 14, color: Color(0xFF2563EB)),
                ],
              ),
            ),
          ),
          const SizedBox(height: 4),
          Text(
            '${MerchantConstants.labelAvailableDeviceCount}: ${merchant.maxDeviceCount - merchant.currentDeviceCount > 0 ? merchant.maxDeviceCount - merchant.currentDeviceCount : 0}',
            style: const TextStyle(fontSize: 13, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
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
                      text: merchant.contactName.isNotEmpty ? merchant.contactName : 'bhanu',
                    ),
                    const SizedBox(height: 14),
                    _buildDetailRow(
                      icon: Icons.phone_rounded,
                      text: merchant.phone.isNotEmpty ? merchant.phone : ' ',
                    ),
                    const SizedBox(height: 14),
                    _buildDetailRow(
                      icon: Icons.person_outline_rounded,
                      text: merchant.merchantGivenId.isNotEmpty ? merchant.merchantGivenId : (merchant.id.isNotEmpty ? merchant.id : '45764400000000'),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildDetailRow(
                      icon: Icons.add_circle_outline_rounded,
                      text: '${MerchantConstants.labelCreationDate}: ${_formatDate(merchant.createdTs)}',
                      iconBgColor: const Color(0xFFF1F5F9),
                      iconColor: const Color(0xFF64748B),
                      textColor: const Color(0xFF64748B),
                    ),
                    const SizedBox(height: 14),
                    _buildDetailRow(
                      icon: Icons.refresh_rounded,
                      text: '${MerchantConstants.labelUpdateDate}: ${_formatDate(merchant.updatedTs)}',
                      iconBgColor: const Color(0xFFF1F5F9),
                      iconColor: const Color(0xFF64748B),
                      textColor: const Color(0xFF64748B),
                    ),
                    const SizedBox(height: 14),
                    if (merchant.email.isNotEmpty)
                      _buildDetailRow(
                        icon: Icons.mail_outline_rounded,
                        text: merchant.email,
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
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.storefront_rounded, size: 20, color: Color(0xFF2563EB)),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            MerchantConstants.labelStoreCount,
                            style: TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${MerchantConstants.labelCount}: $storeCount',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: const Color(0xFFEFF6FF),
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: const Icon(Icons.developer_board_rounded, size: 20, color: Color(0xFF2563EB)),
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            MerchantConstants.labelTerminalCount,
                            style: TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            '${MerchantConstants.labelCount}: ${merchant.currentDeviceCount}',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                          ),
                        ],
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
    showDialog(
      context: parentContext,
      builder: (dialogContext) {
        return _AddStoreDialog(
          parentContext: parentContext,
          merchant: merchant,
        );
      },
    );
  }

  // Stores Tab View (Container Card List View)
  Widget _buildStoresTabContent(BuildContext context, MerchantLoaded state) {
    final stores = state.selectedMerchantStores;
    final merchant = state.selectedMerchant;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Row 1: Search Field in its own row
          TextField(
            decoration: InputDecoration(
              hintText: MerchantConstants.searchStoresPlaceholder,
              hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
              prefixIcon: const Icon(Icons.search_rounded, size: 18, color: Color(0xFF94A3B8)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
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
                borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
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
                  icon: const Icon(Icons.refresh_rounded, size: 16, color: Color(0xFF2563EB)),
                  label: const Text(
                    MerchantConstants.btnRefresh,
                    style: TextStyle(color: Color(0xFF2563EB), fontWeight: FontWeight.bold, fontSize: 13),
                  ),
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Color(0xFFBFDBFE)),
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
                    backgroundColor: const Color(0xFF2563EB),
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
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Text(
                MerchantConstants.noStoresFound,
                style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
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
    final activationDateStr = store.updatedTs > 0 ? _formatDate(store.updatedTs) : '27/08/2026, 15:05:26';

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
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
                          colors: [Color(0xFFEFF6FF), Color(0xFFDBEAFE)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: const Color(0xFFBFDBFE)),
                      ),
                      child: const Icon(Icons.storefront_rounded, size: 22, color: Color(0xFF2563EB)),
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
                              color: Color(0xFF0F172A),
                              letterSpacing: -0.2,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            store.contactName.isNotEmpty
                                ? 'Contact: ${store.contactName}'
                                : 'Merchant: ${store.merchantName}',
                            style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),

                    // Action Buttons (Edit & Delete)
                    Column(
                      children: [
                        Tooltip(
                          message: 'Edit Store',
                          child: InkWell(
                            onTap: () {},
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEFF6FF),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFFBFDBFE)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.edit_outlined, size: 14, color: Color(0xFF2563EB)),
                                  const SizedBox(width: 4),
                                  Text(
                                    MerchantConstants.btnEdit,
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF2563EB)),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        const SizedBox( height: 8),
                        Tooltip(
                          message: 'Delete Store',
                          child: InkWell(
                            onTap: () {},
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEF2F2),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: const Color(0xFFFCA5A5)),
                              ),
                              child: Row(
                                children: [
                                  const Icon(Icons.delete_outline_rounded, size: 14, color: Color(0xFFDC2626)),
                                  const SizedBox(width: 4),
                                  Text(
                                    MerchantConstants.btnDelete,
                                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFFDC2626)),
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
              color: Color(0xFFF8FAFC),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(16),
                bottomRight: Radius.circular(16),
              ),
              border: Border(top: BorderSide(color: Color(0xFFF1F5F9))),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // Status Badge with Green Indicator Dot
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDCFCE7),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 6,
                        height: 6,
                        decoration: const BoxDecoration(
                          color: Color(0xFF16A34A),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Text(
                        store.status.isNotEmpty ? store.status.toUpperCase() : 'ACTIVE',
                        style: const TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF16A34A)),
                      ),
                    ],
                  ),
                ),

                // Activation Date
                Row(
                  children: [
                    const Icon(Icons.calendar_today_rounded, size: 12, color: Color(0xFF64748B)),
                    const SizedBox(width: 6),
                    Text(
                      'Activated: $activationDateStr',
                      style: const TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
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
    final devices = state.selectedMerchantDevices;

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Search Field
          TextField(
            decoration: InputDecoration(
              hintText: 'Search across all fields...',
              hintStyle: const TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
              prefixIcon: const Icon(Icons.search_rounded, size: 18, color: Color(0xFF94A3B8)),
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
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
                borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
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
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: const Text(
                MerchantConstants.noTerminalsFound,
                style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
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
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.04),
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
                                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF64748B), letterSpacing: 0.5),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  serialNumber,
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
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
                                  style: TextStyle(fontSize: 9, fontWeight: FontWeight.bold, color: Color(0xFF64748B), letterSpacing: 0.5),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  terminalId,
                                  style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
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
                        onTap: () {},
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          decoration: BoxDecoration(
                            color: const Color(0xFFEFF6FF),
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFBFDBFE)),
                          ),
                          child: Row(
                            children: [
                              const Icon(Icons.visibility_rounded, size: 16, color: Color(0xFF2563EB)),
                              const SizedBox(width: 4),
                              Text(
                                MerchantConstants.btnLogs,
                                style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF2563EB)),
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
                  Row(
                    children: [
                      if (device.modelName.isNotEmpty) ...[
                        Text(
                          'Model: ${device.modelName}',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF475569), fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(width: 16),
                      ],
                      if (device.storeName.isNotEmpty) ...[
                        Text(
                          'Store: ${device.storeName}',
                          style: const TextStyle(fontSize: 12, color: Color(0xFF475569), fontWeight: FontWeight.w500),
                        ),
                      ],
                    ],
                  ),
                ],
                const SizedBox(height: 14),
                const Divider(height: 1, color: Color(0xFFF1F5F9)),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Text(
                      MerchantConstants.labelTransactions,
                      style: TextStyle(fontSize: 11, fontWeight: FontWeight.bold, color: Color(0xFF64748B)),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: () {},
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
                      onPressed: () {},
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
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.add_rounded, size: 16, color: Colors.white),
                label: const Text(MerchantConstants.btnAddPackageFile, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13)),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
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
        border: Border.all(color: const Color(0xFFE2E8F0)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.03),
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
              color: const Color(0xFFEFF6FF),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: const Color(0xFFBFDBFE)),
            ),
            child: const Icon(Icons.android_rounded, size: 22, color: Color(0xFF2563EB)),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  file.fileName,
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                ),
                const SizedBox(height: 2),
                Text(
                  'Size: ${file.fileSizeInMB} MB  •  Ext: .${file.extensionType}',
                  style: const TextStyle(fontSize: 12, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                ),
              ],
            ),
          ),
          IconButton(
            icon: const Icon(Icons.download_rounded, size: 20, color: Color(0xFF2563EB)),
            onPressed: () {},
            tooltip: MerchantConstants.tooltipDownloadFile,
          ),
        ],
      ),
    );
  }

  Widget _buildDetailRow({
    required IconData icon,
    required String text,
    Color iconBgColor = const Color(0xFFEFF6FF),
    Color iconColor = const Color(0xFF2563EB),
    Color textColor = const Color(0xFF475569),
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
              fontSize: 13,
              fontWeight: FontWeight.w500,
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
            border: Border.all(color: const Color(0xFFE2E8F0)),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF0F172A).withValues(alpha: 0.04),
                blurRadius: 4,
                offset: const Offset(0, 1),
              ),
            ],
          ),
          child: Icon(icon, size: 16, color: const Color(0xFF64748B)),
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

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: List.generate(tabs.length, (index) {
          final isSelected = index == selectedIndex;
          return InkWell(
            onTap: () => context.read<MerchantCubit>().changeTab(index),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
              decoration: BoxDecoration(
                border: Border(
                  bottom: BorderSide(
                    color: isSelected ? const Color(0xFF2563EB) : Colors.transparent,
                    width: 2,
                  ),
                ),
              ),
              child: Text(
                tabs[index],
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF64748B),
                ),
              ),
            ),
          );
        }),
      ),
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
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFCBD5E1), width: 1),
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
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w500,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {},
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF2563EB),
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

// Add New Merchant Dialog (Matching User Management Dialog UI)
class _AddMerchantDialog extends StatefulWidget {
  final BuildContext parentContext;

  const _AddMerchantDialog({required this.parentContext});

  @override
  State<_AddMerchantDialog> createState() => _AddMerchantDialogState();
}

class _AddMerchantDialogState extends State<_AddMerchantDialog> {
  final _nameController = TextEditingController();
  final _merchantIdController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _contactNameController = TextEditingController();
  final _maxDeviceCountController = TextEditingController();

  String? _merchantIdError;
  bool _isSubmitting = false;

  @override
  void dispose() {
    _nameController.dispose();
    _merchantIdController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _contactNameController.dispose();
    _maxDeviceCountController.dispose();
    super.dispose();
  }

  void _dismissKeyboardAndPop() {
    FocusScope.of(context).unfocus();
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    FocusManager.instance.primaryFocus?.unfocus();

    final name = _nameController.text.trim();
    final merchantGivenId = _merchantIdController.text.trim();
    final email = _emailController.text.trim();
    final phone = _phoneController.text.trim();
    final contactName = _contactNameController.text.trim();
    final maxDeviceCount = _maxDeviceCountController.text.trim();

    if (merchantGivenId.length != 15 || !RegExp(r'^\d{15}$').hasMatch(merchantGivenId)) {
      setState(() {
        _merchantIdError = MerchantConstants.errMerchantIdLength;
      });
      return;
    } else {
      setState(() {
        _merchantIdError = null;
      });
    }

    if (name.isEmpty) return;

    setState(() {
      _isSubmitting = true;
    });

    final messenger = ScaffoldMessenger.of(widget.parentContext);

    final success = await widget.parentContext.read<MerchantCubit>().createNewMerchant(
      name: name,
      email: email,
      phone: phone,
      merchantGivenId: merchantGivenId,
      contactName: contactName,
      maxDeviceCount: maxDeviceCount.isNotEmpty ? maxDeviceCount : '10',
    );

    if (mounted) {
      setState(() {
        _isSubmitting = false;
      });
      if (success) {
        Navigator.of(context).pop();
        messenger.showSnackBar(
          const SnackBar(
            content: Text(MerchantConstants.merchantCreatedSuccess),
            backgroundColor: Color(0xFF10B981),
          ),
        );
      } else {
        messenger.showSnackBar(
          const SnackBar(
            content: Text('Failed to create merchant'),
            backgroundColor: Color(0xFFEF4444),
          ),
        );
      }
    }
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
                            Icons.storefront_rounded,
                            color: Color(0xFF2563EB),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: const [
                            Text(
                              MerchantConstants.addMerchantTitle,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.3,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'Enter merchant details to create \n new merchant',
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

                // Form Fields (Row 1: Name & Id)
                Row(
                  children: [
                    Expanded(
                      child: _buildInputField(
                        controller: _nameController,
                        label: MerchantConstants.labelMerchantNameInput,
                        prefixIcon: Icons.storefront_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildInputField(
                        controller: _merchantIdController,
                        label: MerchantConstants.labelMerchantIdInput,
                        prefixIcon: Icons.badge_outlined,
                        keyboardType: TextInputType.number,
                        errorText: _merchantIdError,
                        onChanged: (_) {
                          if (_merchantIdError != null) {
                            setState(() {
                              _merchantIdError = null;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Row 2: Email
                _buildInputField(
                  controller: _emailController,
                  label: MerchantConstants.labelMerchantEmailInput,
                  prefixIcon: Icons.email_outlined,
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 14),

                // Row 3: Phone
                _buildInputField(
                  controller: _phoneController,
                  label: MerchantConstants.labelMerchantPhoneInput,
                  prefixIcon: Icons.phone_outlined,
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 14),

                // Row 4: Contact Name
                _buildInputField(
                  controller: _contactNameController,
                  label: MerchantConstants.labelContactNameInput,
                  prefixIcon: Icons.person_outline_rounded,
                ),
                const SizedBox(height: 14),

                // Row 5: Max Device Count
                _buildInputField(
                  controller: _maxDeviceCountController,
                  label: MerchantConstants.labelMaxDeviceCountInput,
                  prefixIcon: Icons.devices_outlined,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 24),

                // Action Buttons Row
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
                        MerchantConstants.btnCancel,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _isSubmitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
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
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    IconData? prefixIcon,
    TextInputType keyboardType = TextInputType.text,
    String? errorText,
    ValueChanged<String>? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: controller,
          keyboardType: keyboardType,
          onChanged: onChanged,
          style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A), fontWeight: FontWeight.w500),
          decoration: InputDecoration(
            labelText: label,
            labelStyle: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
            prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 18, color: const Color(0xFF64748B)) : null,
            filled: true,
            fillColor: Colors.white,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: errorText != null ? const Color(0xFFEF4444) : const Color(0xFFCBD5E1)),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: errorText != null ? const Color(0xFFEF4444) : const Color(0xFF2563EB), width: 1.5),
            ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 4),
          Text(
            errorText,
            style: const TextStyle(fontSize: 11, color: Color(0xFFEF4444), fontWeight: FontWeight.w500),
          ),
        ],
      ],
    );
  }
}

// Change Device Limit Dialog (Matching User Management Dialog UI)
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
      text: widget.merchant.maxDeviceCount > 0 ? widget.merchant.maxDeviceCount.toString() : '100',
    );
  }

  @override
  void dispose() {
    _limitController.dispose();
    super.dispose();
  }

  void _dismissKeyboardAndPop() {
    FocusScope.of(context).unfocus();
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    FocusManager.instance.primaryFocus?.unfocus();

    final inputVal = int.tryParse(_limitController.text.trim());
    if (inputVal == null || inputVal <= 0) {
      setState(() {
        _errorMessage = 'Please enter a valid positive limit.';
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final messenger = ScaffoldMessenger.of(widget.parentContext);

    final result = await widget.parentContext.read<MerchantCubit>().changeMaxDeviceLimit(
      merchantId: widget.merchant.id,
      requestedLimit: inputVal,
    );

    if (mounted) {
      setState(() {
        _isSubmitting = false;
      });
    }

    if (result.success) {
      if (mounted) Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: const Color(0xFF10B981),
        ),
      );
    } else {
      if (mounted) {
        setState(() {
          _errorMessage = result.message;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final merchantGivenIdStr = widget.merchant.merchantGivenId.isNotEmpty
        ? widget.merchant.merchantGivenId
        : (widget.merchant.id.isNotEmpty ? widget.merchant.id : '234567898765678');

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
          constraints: const BoxConstraints(maxWidth: 480),
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row with Icon Badge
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
                            Icons.speed_rounded,
                            color: Color(0xFF2563EB),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              MerchantConstants.changeDeviceLimitTitle,
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.3,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              '${widget.merchant.name} (ID: $merchantGivenIdStr)',
                              style: const TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: Color(0xFF2563EB),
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

                // Active Devices & Current Limit Status Cards
                Row(
                  children: [
                    Expanded(
                      child: Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              MerchantConstants.labelActiveDevicesNow,
                              style: TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${widget.merchant.currentDeviceCount}',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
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
                          border: Border.all(color: const Color(0xFFE2E8F0)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Current limit:',
                              style: TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${widget.merchant.maxDeviceCount > 0 ? widget.merchant.maxDeviceCount : 100}',
                              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                // Error Alert Box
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
                  const SizedBox(height: 16),
                ],

                // New Device Limit Input Field
                TextField(
                  controller: _limitController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A), fontWeight: FontWeight.w500),
                  decoration: InputDecoration(
                    labelText: MerchantConstants.labelNewDeviceLimit,
                    labelStyle: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
                    prefixIcon: const Icon(Icons.edit_rounded, size: 18, color: Color(0xFF64748B)),
                    filled: true,
                    fillColor: Colors.white,
                    contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
                    ),
                    enabledBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: _errorMessage != null ? const Color(0xFFEF4444) : const Color(0xFFCBD5E1),
                      ),
                    ),
                    focusedBorder: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide(
                        color: _errorMessage != null ? const Color(0xFFEF4444) : const Color(0xFF2563EB),
                        width: 1.5,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 24),

                // Action Buttons Row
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
                        MerchantConstants.btnCancel,
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _isSubmitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : const Text(
                              MerchantConstants.btnSaveLimit,
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// Add Store Dialog (Matching media_1788175279936.png)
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
    FocusScope.of(context).unfocus();
    FocusManager.instance.primaryFocus?.unfocus();
    Navigator.of(context).pop();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    FocusManager.instance.primaryFocus?.unfocus();

    final storeName = _storeNameController.text.trim();
    if (storeName.isEmpty) {
      setState(() {
        _errorMessage = 'Store Name is required';
      });
      return;
    }

    setState(() {
      _isSubmitting = true;
      _errorMessage = null;
    });

    final messenger = ScaffoldMessenger.of(widget.parentContext);

    final result = await widget.parentContext.read<MerchantCubit>().createNewStore(
      name: storeName,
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

    if (mounted) {
      setState(() {
        _isSubmitting = false;
      });
    }

    if (result.success) {
      if (mounted) Navigator.of(context).pop();
      messenger.showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: const Color(0xFF10B981),
        ),
      );
    } else {
      if (mounted) {
        setState(() {
          _errorMessage = result.message;
        });
      }
    }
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
          constraints: const BoxConstraints(maxWidth: 540),
          padding: const EdgeInsets.all(24),
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header with Close Button (Matching media_1788175279936.png & User Management)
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
                            Icons.storefront_rounded,
                            color: Color(0xFF2563EB),
                            size: 22,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Add Store',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                letterSpacing: -0.3,
                                color: Color(0xFF0F172A),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Enter store details under ${widget.merchant.name}',
                              style: const TextStyle(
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

                // Error Alert Banner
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
                  const SizedBox(height: 16),
                ],

                // Form Fields (Matching media_1788175279936.png)
                // Row 1: Store Name * | Email
                Row(
                  children: [
                    Expanded(
                      child: _buildInputField(
                        controller: _storeNameController,
                        label: 'Store Name *',
                        prefixIcon: Icons.storefront_outlined,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildInputField(
                        controller: _emailController,
                        label: 'Email',
                        prefixIcon: Icons.email_outlined,
                        keyboardType: TextInputType.emailAddress,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Row 2: Contact Name | Contact Number
                Row(
                  children: [
                    Expanded(
                      child: _buildInputField(
                        controller: _contactNameController,
                        label: 'Contact Name',
                        prefixIcon: Icons.person_outline_rounded,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildInputField(
                        controller: _contactNumberController,
                        label: 'Contact Number',
                        prefixIcon: Icons.phone_outlined,
                        keyboardType: TextInputType.phone,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Row 3: Area | Pin Code
                Row(
                  children: [
                    Expanded(
                      child: _buildInputField(
                        controller: _areaController,
                        label: 'Area',
                        prefixIcon: Icons.location_on_outlined,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildInputField(
                        controller: _pinCodeController,
                        label: 'Pin Code',
                        prefixIcon: Icons.pin_drop_outlined,
                        keyboardType: TextInputType.number,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Row 4: State | Locality
                Row(
                  children: [
                    Expanded(
                      child: _buildInputField(
                        controller: _stateController,
                        label: 'State',
                        prefixIcon: Icons.map_outlined,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildInputField(
                        controller: _localityController,
                        label: 'Locality',
                        prefixIcon: Icons.near_me_outlined,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Row 5: Heart Beat Interval (Full width)
                _buildInputField(
                  controller: _heartBeatIntervalController,
                  label: 'Heart Beat Interval',
                  prefixIcon: Icons.timer_outlined,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 14),

                // Row 6: Max Device Count (Full width)
                _buildInputField(
                  controller: _maxDeviceCountController,
                  label: 'Max Device Count',
                  prefixIcon: Icons.devices_outlined,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 24),

                // Action Buttons Row (Cancel & Submit)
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
                        'Cancel',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton(
                      onPressed: _isSubmitting ? null : _submit,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        elevation: 0,
                        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: _isSubmitting
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                            )
                          : const Text(
                              'Submit',
                              style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String label,
    IconData? prefixIcon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A), fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
        prefixIcon: prefixIcon != null ? Icon(prefixIcon, size: 18, color: const Color(0xFF64748B)) : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFCBD5E1)),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2563EB), width: 1.5),
        ),
      ),
    );
  }
}
