import 'package:flutter/material.dart';
import '../app/routes/app_routes.dart';

import '../core/constants/app_constants.dart';

class CustomDrawer extends StatefulWidget {
  final String currentRoute;

  const CustomDrawer({
    super.key,
    required this.currentRoute,
  });

  @override
  State<CustomDrawer> createState() => _CustomDrawerState();
}

class _CustomDrawerState extends State<CustomDrawer> {
  bool _adminExpanded = true;
  bool _deviceMgmtExpanded = true;
  bool _reportsExpanded = false;
  bool _reviewsExpanded = false;
  bool _historyExpanded = false;

  @override
  void initState() {
    super.initState();
    _expandBasedOnRoute();
  }

  void _expandBasedOnRoute() {
    final route = widget.currentRoute;
    if (route == AppRoutes.user ||
        route == AppRoutes.role ||
        route == AppRoutes.acquirer ||
        route == AppRoutes.merchant) {
      _adminExpanded = true;
    }
    if (route == AppRoutes.device || route == AppRoutes.model) {
      _deviceMgmtExpanded = true;
    }
    if (route == AppRoutes.deviceConnectionReport ||
        route == AppRoutes.deviceHeartBeatHistory ||
        route == AppRoutes.deviceSearchReport ||
        route == AppRoutes.parametersStatus ||
        route == AppRoutes.swapDeviceStatus ||
        route == AppRoutes.systemAuditReport) {
      _reportsExpanded = true;
    }
    if (route == AppRoutes.reviews) {
      _reviewsExpanded = true;
    }
    if (route == AppRoutes.history || route == AppRoutes.rkiKeysStatus) {
      _historyExpanded = true;
    }
  }

  bool _isCategoryActive(List<String> routes) {
    return routes.contains(widget.currentRoute);
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      child: SizedBox(
        width: 270,
        child: Column(
          children: [
            // Drawer Header Banner
            Container(
              padding: const EdgeInsets.fromLTRB(18, 20, 18, 16),
              decoration: const BoxDecoration(
                color: Color(0xFF0F172A),
              ),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2563EB), Color(0xFF3B82F6)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(12),
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF2563EB).withValues(alpha: 0.4),
                          blurRadius: 8,
                          offset: const Offset(0, 3),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.point_of_sale_rounded,
                      color: Colors.white,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: const [
                        Text(
                          AppConstants.drawerTitle,
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: Colors.white,
                            letterSpacing: -0.3,
                          ),
                        ),
                        SizedBox(height: 2),
                        Text(
                          AppConstants.drawerSubtitle,
                          style: TextStyle(
                            fontSize: 11,
                            color: Color(0xFF94A3B8),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const Divider(color: Color(0xFFE2E8F0), height: 1),

            // Navigation List
            Expanded(
              child: ListView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                children: [
                  // Home Top Nav Item
                  _buildNavItem(
                    icon: Icons.space_dashboard_rounded,
                    title: AppConstants.navHome,
                    route: AppRoutes.dashboard,
                  ),
                  const SizedBox(height: 6),

                  // Administration Category
                  _buildExpandableCategory(
                    icon: Icons.admin_panel_settings_rounded,
                    title: AppConstants.navAdministration,
                    isExpanded: _adminExpanded,
                    isActive: _isCategoryActive([
                      AppRoutes.user,
                      AppRoutes.role,
                      AppRoutes.acquirer,
                      AppRoutes.merchant,
                    ]),
                    onToggle: () => setState(() => _adminExpanded = !_adminExpanded),
                    children: [
                      _buildSubNavItem(
                        icon: Icons.manage_accounts_rounded,
                        title: AppConstants.navUsersManagement,
                        route: AppRoutes.user,
                      ),
                      _buildSubNavItem(
                        icon: Icons.shield_outlined,
                        title: AppConstants.navRolesManagement,
                        route: AppRoutes.role,
                      ),
                      _buildSubNavItem(
                        icon: Icons.account_balance_rounded,
                        title: AppConstants.navAcquirers,
                        route: AppRoutes.acquirer,
                      ),
                      _buildSubNavItem(
                        icon: Icons.storefront_rounded,
                        title: AppConstants.navMerchants,
                        route: AppRoutes.merchant,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Device Management Category
                  _buildExpandableCategory(
                    icon: Icons.devices_other_rounded,
                    title: AppConstants.navDeviceManagement,
                    isExpanded: _deviceMgmtExpanded,
                    isActive: _isCategoryActive([
                      AppRoutes.device,
                      AppRoutes.model,
                    ]),
                    onToggle: () => setState(() => _deviceMgmtExpanded = !_deviceMgmtExpanded),
                    children: [
                      _buildSubNavItem(
                        icon: Icons.point_of_sale_rounded,
                        title: AppConstants.navDevices,
                        route: AppRoutes.device,
                      ),
                      _buildSubNavItem(
                        icon: Icons.category_rounded,
                        title: AppConstants.navModel,
                        route: AppRoutes.model,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Reports Category
                  _buildExpandableCategory(
                    icon: Icons.insert_chart_rounded,
                    title: AppConstants.navReports,
                    isExpanded: _reportsExpanded,
                    isActive: _isCategoryActive([
                      AppRoutes.deviceConnectionReport,
                      AppRoutes.deviceHeartBeatHistory,
                      AppRoutes.deviceSearchReport,
                      AppRoutes.parametersStatus,
                      AppRoutes.swapDeviceStatus,
                      AppRoutes.systemAuditReport,
                    ]),
                    onToggle: () => setState(() => _reportsExpanded = !_reportsExpanded),
                    children: [
                      _buildSubNavItem(
                        icon: Icons.wifi_tethering_rounded,
                        title: AppConstants.navDeviceConnectionReport,
                        route: AppRoutes.deviceConnectionReport,
                      ),
                      _buildSubNavItem(
                        icon: Icons.monitor_heart_rounded,
                        title: AppConstants.navDeviceHeartBeatHistory,
                        route: AppRoutes.deviceHeartBeatHistory,
                      ),
                      _buildSubNavItem(
                        icon: Icons.manage_search_rounded,
                        title: AppConstants.navDeviceSearchReport,
                        route: AppRoutes.deviceSearchReport,
                      ),
                      _buildSubNavItem(
                        icon: Icons.tune_rounded,
                        title: AppConstants.navParametersStatus,
                        route: AppRoutes.parametersStatus,
                      ),
                      _buildSubNavItem(
                        icon: Icons.sync_alt_rounded,
                        title: AppConstants.navSwapDeviceStatus,
                        route: AppRoutes.swapDeviceStatus,
                      ),
                      _buildSubNavItem(
                        icon: Icons.fact_check_rounded,
                        title: AppConstants.navSystemAuditReport,
                        route: AppRoutes.systemAuditReport,
                      ),
                      _buildSubNavItem(
                        icon: Icons.key_rounded,
                        title: AppConstants.navRkiKeysStatus,
                        route: AppRoutes.rkiKeysStatus,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // Reviews Category
                  _buildExpandableCategory(
                    icon: Icons.rate_review_rounded,
                    title: 'Reviews',
                    isExpanded: _reviewsExpanded,
                    isActive: _isCategoryActive([
                      AppRoutes.reviews,
                    ]),
                    onToggle: () => setState(() => _reviewsExpanded = !_reviewsExpanded),
                    children: [
                      _buildSubNavItem(
                        icon: Icons.assignment_turned_in_rounded,
                        title: 'All Requests',
                        route: AppRoutes.reviews,
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),

                  // History Category
                  _buildExpandableCategory(
                    icon: Icons.history_toggle_off_rounded,
                    title: 'History',
                    isExpanded: _historyExpanded,
                    isActive: _isCategoryActive([
                      AppRoutes.history,
                      AppRoutes.rkiKeysStatus,
                    ]),
                    onToggle: () => setState(() => _historyExpanded = !_historyExpanded),
                    children: [
                      _buildSubNavItem(
                        icon: Icons.published_with_changes_rounded,
                        title: 'Release Logs',
                        route: AppRoutes.history,
                      ),

                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String title,
    required String route,
  }) {
    final isSelected = widget.currentRoute == route;

    return Material(
      color: isSelected ? const Color(0xFFEFF6FF) : Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () {
          if (widget.currentRoute != route) {
            Navigator.of(context).pushReplacementNamed(route);
          }
        },
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(12),
            border: isSelected
                ? Border.all(color: const Color(0xFFBFDBFE), width: 1)
                : null,
          ),
          child: Row(
            children: [
              Container(
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                  color: isSelected
                      ? const Color(0xFF2563EB)
                      : const Color(0xFFF1F5F9),
                  borderRadius: BorderRadius.circular(9),
                ),
                child: Icon(
                  icon,
                  size: 18,
                  color: isSelected ? Colors.white : const Color(0xFF64748B),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                    color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF334155),
                  ),
                ),
              ),
              if (isSelected)
                Container(
                  width: 6,
                  height: 6,
                  decoration: const BoxDecoration(
                    color: Color(0xFF2563EB),
                    shape: BoxShape.circle,
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildExpandableCategory({
    required IconData icon,
    required String title,
    required bool isExpanded,
    required bool isActive,
    required VoidCallback onToggle,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Material(
          color: isActive && !isExpanded
              ? const Color(0xFFEFF6FF).withValues(alpha: 0.6)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(12),
          child: InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(7),
                    decoration: BoxDecoration(
                      color: isActive
                          ? const Color(0xFF2563EB).withValues(alpha: 0.12)
                          : const Color(0xFFF1F5F9),
                      borderRadius: BorderRadius.circular(9),
                    ),
                    child: Icon(
                      icon,
                      size: 18,
                      color: isActive ? const Color(0xFF2563EB) : const Color(0xFF64748B),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: isActive ? FontWeight.w700 : FontWeight.w600,
                        color: isActive ? const Color(0xFF2563EB) : const Color(0xFF334155),
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: isExpanded ? 0.25 : 0.0,
                    duration: const Duration(milliseconds: 200),
                    child: Icon(
                      Icons.chevron_right_rounded,
                      size: 18,
                      color: isActive ? const Color(0xFF2563EB) : const Color(0xFF94A3B8),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
        if (isExpanded)
          Padding(
            padding: const EdgeInsets.only(left: 12, top: 4, bottom: 4),
            child: Column(
              children: children,
            ),
          ),
      ],
    );
  }

  Widget _buildSubNavItem({
    required IconData icon,
    required String title,
    required String route,
  }) {
    final isSelected = widget.currentRoute == route;

    return Container(
      margin: const EdgeInsets.only(top: 3, bottom: 3),
      child: Material(
        color: isSelected ? const Color(0xFFEFF6FF) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            if (widget.currentRoute != route) {
              Navigator.of(context).pushReplacementNamed(route);
            }
          },
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(10),
              border: isSelected
                  ? Border.all(color: const Color(0xFFBFDBFE), width: 1)
                  : null,
            ),
            child: Row(
              children: [
                // Icon BEFORE each tab text name
                Icon(
                  icon,
                  size: 17,
                  color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF64748B),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                      color: isSelected ? const Color(0xFF2563EB) : const Color(0xFF475569),
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (isSelected)
                  Container(
                    width: 5,
                    height: 5,
                    decoration: const BoxDecoration(
                      color: Color(0xFF2563EB),
                      shape: BoxShape.circle,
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
