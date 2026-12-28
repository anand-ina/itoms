import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import '../../../../app/routes/app_routes.dart';
import '../../../../app/theme/app_theme.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/widgets/brand_pattern_background.dart';
import '../../../../core/widgets/custom_loader.dart';
import '../../../../shared_widgets/custom_drawer.dart';
import '../../../../shared_widgets/custom_header.dart';
import '../../constants/device_detail_constants.dart';
import '../../data/models/device_associated_acquirer_model.dart';
import '../../data/models/device_heartbeat_report_model.dart';
import '../../data/models/device_item_model.dart';
import '../../data/models/device_overview_model.dart';
import '../../data/models/device_transaction_model.dart';
import '../../data/repositories/device_detail_repository.dart';
import '../cubit/device_detail_cubit.dart';
import '../cubit/device_detail_state.dart';

class DeviceDetailScreen extends StatelessWidget {
  final DeviceItemModel device;

  const DeviceDetailScreen({super.key, required this.device});

  @override
  Widget build(BuildContext context) {
    final repository = DeviceDetailRepository(apiClient: ApiClient());

    return BlocProvider<DeviceDetailCubit>(
      create: (_) => DeviceDetailCubit(repository: repository)
        ..fetchDeviceDetails(
          serialNumber: device.serialNumber,
          deviceId: device.id,
        ),
      child: DeviceDetailView(device: device),
    );
  }
}

class DeviceDetailView extends StatefulWidget {
  final DeviceItemModel device;

  const DeviceDetailView({super.key, required this.device});

  @override
  State<DeviceDetailView> createState() => _DeviceDetailViewState();
}

class _DeviceDetailViewState extends State<DeviceDetailView> {
  final ScrollController _scrollController = ScrollController();

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  String _formatTimestamp(int ms) {
    if (ms <= 0) return '-';
    try {
      final dt = DateTime.fromMillisecondsSinceEpoch(ms);
      final day = dt.day.toString().padLeft(2, '0');
      final month = dt.month.toString().padLeft(2, '0');
      final year = dt.year;
      final hour = dt.hour.toString().padLeft(2, '0');
      final minute = dt.minute.toString().padLeft(2, '0');
      final second = dt.second.toString().padLeft(2, '0');
      return '$day/$month/$year, $hour:$minute:$second';
    } catch (_) {
      return ms.toString();
    }
  }

  String _formatGraphDateLabel(String rawDate) {
    if (rawDate.isEmpty) return '';
    try {
      if (rawDate.contains('-')) {
        final parts = rawDate.split('T').first.split('-');
        if (parts.length == 3) {
          final day = parts[2];
          final month = int.tryParse(parts[1]) ?? 0;
          const monthNames = [
            '', 'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
            'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'
          ];
          if (month >= 1 && month <= 12) {
            return '$day ${monthNames[month]}';
          }
          return '${parts[2]}/${parts[1]}';
        }
      }
      if (rawDate.contains('/')) {
        final parts = rawDate.split(' ').first.split('/');
        if (parts.length >= 2) {
          return '${parts[0]}/${parts[1]}';
        }
      }
    } catch (_) {}
    return rawDate;
  }

  @override
  Widget build(BuildContext context) {
    return BrandPatternBackground(
      backgroundColor: AppTheme.surfaceTint,
      intensity: 0.65,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: const CustomHeader(),
        drawer: const Drawer(
          child: SafeArea(
            top: false,
            bottom: true,
            child: CustomDrawer(currentRoute: AppRoutes.device),
          ),
        ),
        body: SafeArea(
          top: false,
          bottom: true,
          child: BlocBuilder<DeviceDetailCubit, DeviceDetailState>(
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Sticky Top Header + Tab Bar
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            InkWell(
                              onTap: () => Navigator.of(context).pop(),
                              child: const Text(
                                DeviceDetailConstants.breadcrumbParent,
                                style: TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF94A3B8),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                            const SizedBox(width: 6),
                            const Icon(Icons.chevron_right_rounded, size: 16, color: Color(0xFF94A3B8)),
                            const SizedBox(width: 6),
                            const Text(
                              DeviceDetailConstants.breadcrumbChild,
                              style: TextStyle(
                                fontSize: 12,
                                color: Color(0xFF64748B),
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Compact Pinned Device Summary Card
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: const Color(0xFFE2E8F0)),
                          ),
                          child: Row(
                            children: [
                              IconButton(
                                icon: const Icon(Icons.arrow_back_rounded, color: Color(0xFF334155), size: 20),
                                onPressed: () => Navigator.of(context).pop(),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(),
                              ),
                              const SizedBox(width: 10),
                              Image.network(
                                DeviceDetailConstants.deviceIconNetworkUrl,
                                height: 32,
                                width: 32,
                                fit: BoxFit.contain,
                                errorBuilder: (context, error, stackTrace) => Container(
                                  padding: const EdgeInsets.all(5),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEFF6FF),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.point_of_sale_rounded, color: AppTheme.primaryBlue, size: 18),
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      DeviceDetailConstants.detailTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13.5,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF0F172A),
                                      ),
                                    ),
                                    Text(
                                      widget.device.serialNumber,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w600,
                                        color: AppTheme.primaryBlue,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              _OnlineStatusBadge(
                                onlineStatus: state is DeviceDetailLoaded &&
                                        state.overview.onlineStatus.isNotEmpty
                                    ? state.overview.onlineStatus
                                    : widget.device.onlineStatus,
                                isLoading: state is DeviceDetailLoading,
                              ),
                            ],
                          ),
                        ),
                        if (state is DeviceDetailLoaded) ...[
                          const SizedBox(height: 8),
                          _buildNavigationTabs(context, state.selectedTab),
                        ],
                      ],
                    ),
                  ),

                  // Scrollable Tab Body
                  Expanded(
                    child: SingleChildScrollView(
                      controller: _scrollController,
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 20),
                      child: _buildBodyContent(context, state),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildBodyContent(BuildContext context, DeviceDetailState state) {
    if (state is DeviceDetailLoading || state is DeviceDetailInitial) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 60),
        child: CustomLoader(message: 'Loading device overview...', size: 68),
      );
    } else if (state is DeviceDetailError) {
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
                onPressed: () => context.read<DeviceDetailCubit>().fetchDeviceDetails(
                      serialNumber: widget.device.serialNumber,
                      deviceId: widget.device.id,
                    ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    } else if (state is DeviceDetailLoaded) {
      if (state.selectedTab == 0) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildStatsRow(state.overview),
            const SizedBox(height: 10),
            _buildTerminalDetailsSection(state.overview),
            const SizedBox(height: 10),
            _buildAuditDetailsSection(state.auditList),
            const SizedBox(height: 10),
            _buildNetworkSection(state.overview),
            const SizedBox(height: 10),
            _buildGraphCard(
              title: 'Activity',
              dataMap: state.activityGraph.isNotEmpty
                  ? state.activityGraph
                  : state.overview.activityGraph,
              lineColor: const Color(0xFF3B82F6),
            ),
            const SizedBox(height: 10),
            _buildLocationSection(state.overview),
            const SizedBox(height: 10),
            _buildGraphCardWithFilter(
              context: context,
              title: DeviceDetailConstants.sectionTrafficMB,
              dataMap: state.trafficGraph.isNotEmpty
                  ? state.trafficGraph
                  : state.overview.trafficGraph,
              selectedFilter: state.trafficSortBy,
              lineColor: const Color(0xFF3B82F6),
              onFilterChanged: (val) {
                context.read<DeviceDetailCubit>().changeTrafficFilter(widget.device.serialNumber, val);
              },
            ),
            const SizedBox(height: 10),
            _buildCardMethodSection(),
            const SizedBox(height: 10),
            _buildGraphCardWithFilter(
              context: context,
              title: DeviceDetailConstants.sectionAverageSignal,
              dataMap: state.signalGraph.isNotEmpty
                  ? state.signalGraph
                  : state.overview.signalGraph,
              selectedFilter: state.signalSortBy,
              lineColor: const Color(0xFF3B82F6),
              onFilterChanged: (val) {
                context.read<DeviceDetailCubit>().changeSignalFilter(widget.device.serialNumber, val);
              },
            ),
          ],
        );
      } else if (state.selectedTab == 1) {
        return _buildAcquirersTab(state);
      } else if (state.selectedTab == 2) {
        return _buildTransactionsTab(context, state);
      } else if (state.selectedTab == 3) {
        return _buildHeartBeatTab(state);
      } else if (state.selectedTab == 4) {
        return _buildInstalledAppsTab(state);
      } else {
        return _buildTabPlaceholder(state.selectedTab);
      }
    }
    return const SizedBox.shrink();
  }

  Widget _buildNavigationTabs(BuildContext context, int selectedIndex) {
    final tabs = [
      DeviceDetailConstants.tabOverview,
      DeviceDetailConstants.tabAcquirer,
      DeviceDetailConstants.tabTransactions,
      DeviceDetailConstants.tabHeartBeat,
      DeviceDetailConstants.tabInstalledApps,
    ];

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: List.generate(tabs.length, (index) {
              final isSelected = index == selectedIndex;
              return InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: () {
                  if (_scrollController.hasClients) {
                    _scrollController.jumpTo(0);
                  }
                  context.read<DeviceDetailCubit>().changeTab(
                        index,
                        deviceId: widget.device.id,
                        serialNumber: widget.device.serialNumber,
                        tid: widget.device.terminalId,
                      );
                },
                child: IntrinsicWidth(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(14, 9, 14, 6),
                        child: Text(
                          tabs[index],
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                            color: isSelected
                                ? AppTheme.primaryBlue
                                : const Color(0xFF64748B),
                          ),
                        ),
                      ),
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 200),
                        curve: Curves.easeOutCubic,
                        height: 3.5,
                        margin: const EdgeInsets.symmetric(horizontal: 10),
                        decoration: BoxDecoration(
                          color: isSelected
                              ? AppTheme.primaryBlue
                              : Colors.transparent,
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(6),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  Widget _buildStatsRow(DeviceOverviewModel overview) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth > 700;
        if (isWide) {
          return Row(
            children: [
              Expanded(
                child: _buildStatCard(
                  icon: Icons.storage_rounded,
                  iconBgColor: const Color(0xFFEFF6FF),
                  iconColor: AppTheme.primaryBlue,
                  value: '${overview.totalStorage}/${overview.currentStorage}',
                  label: DeviceDetailConstants.labelStorage,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.show_chart_rounded,
                  iconBgColor: const Color(0xFFEFF6FF),
                  iconColor: AppTheme.primaryBlue,
                  value: '${overview.totalTraffic.toStringAsFixed(0)} MB',
                  label: DeviceDetailConstants.labelTraffic,
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: _buildStatCard(
                  icon: Icons.battery_full_rounded,
                  iconBgColor: const Color(0xFFEFF6FF),
                  iconColor: AppTheme.primaryBlue,
                  value: '${overview.batteryStatus} %',
                  label: DeviceDetailConstants.labelBattery,
                ),
              ),
            ],
          );
        }

        return Column(
          children: [
            _buildStatCard(
              icon: Icons.storage_rounded,
              iconBgColor: const Color(0xFFEFF6FF),
              iconColor: AppTheme.primaryBlue,
              value: '${overview.totalStorage}/${overview.currentStorage}',
              label: DeviceDetailConstants.labelStorage,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: _buildStatCard(
                    icon: Icons.show_chart_rounded,
                    iconBgColor: const Color(0xFFEFF6FF),
                    iconColor: AppTheme.primaryBlue,
                    value: '${overview.totalTraffic.toStringAsFixed(0)} MB',
                    label: DeviceDetailConstants.labelTraffic,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _buildStatCard(
                    icon: Icons.battery_full_rounded,
                    iconBgColor: const Color(0xFFEFF6FF),
                    iconColor: AppTheme.primaryBlue,
                    value: '${overview.batteryStatus} %',
                    label: DeviceDetailConstants.labelBattery,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }

  Widget _buildStatCard({
    required IconData icon,
    required Color iconBgColor,
    required Color iconColor,
    required String value,
    required String label,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconBgColor,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: iconColor, size: 18),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 14.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTerminalDetailsSection(DeviceOverviewModel overview) {
    final fields = [
      MapEntry(
        DeviceDetailConstants.fieldCreationTime,
        overview.terminalCreationTime > 0
            ? overview.terminalCreationTime.toString()
            : '-',
      ),
      MapEntry(
        DeviceDetailConstants.fieldLastBootTime,
        _formatTimestamp(overview.lastBootTime),
      ),
      const MapEntry(
        DeviceDetailConstants.fieldCurrentRunningTime,
        '-',
      ),
      const MapEntry(
        DeviceDetailConstants.fieldMCC,
        '-',
      ),
      const MapEntry(
        DeviceDetailConstants.fieldManager,
        '-',
      ),
      const MapEntry(
        DeviceDetailConstants.fieldManagerEmail,
        '-',
      ),
      const MapEntry(
        DeviceDetailConstants.fieldAddress,
        '-',
      ),
      const MapEntry(
        DeviceDetailConstants.fieldRemark,
        '-',
      ),
    ];

    return _buildSectionCard(
      title: DeviceDetailConstants.sectionTerminalDetails,
      icon: Icons.build_circle_outlined,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final fieldWidth = (constraints.maxWidth - 16) / 2;

          return Wrap(
            spacing: 16,
            runSpacing: 12,
            children: fields
                .map(
                  (field) => SizedBox(
                width: fieldWidth,
                child: _buildDetailField(
                  label: field.key,
                  value: field.value,
                ),
              ),
            )
                .toList(),
          );
        },
      ),
    );
  }

  Widget _buildDetailField({
    required String label,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Color(0xFF0F172A),
            height: 1.3,
          ),
        ),
      ],
    );
  }



  // Widget _buildTerminalDetailsSection(DeviceOverviewModel overview) {
  //   final fields = [
  //     MapEntry(DeviceDetailConstants.fieldCreationTime, overview.terminalCreationTime > 0 ? overview.terminalCreationTime.toString() : '-'),
  //     MapEntry(DeviceDetailConstants.fieldLastBootTime, _formatTimestamp(overview.lastBootTime)),
  //     const MapEntry(DeviceDetailConstants.fieldCurrentRunningTime, '-'),
  //     const MapEntry(DeviceDetailConstants.fieldMCC, '-'),
  //     const MapEntry(DeviceDetailConstants.fieldManager, '-'),
  //     const MapEntry(DeviceDetailConstants.fieldManagerEmail, '-'),
  //     const MapEntry(DeviceDetailConstants.fieldAddress, '-'),
  //     const MapEntry(DeviceDetailConstants.fieldRemark, '-'),
  //   ];
  //
  //   return _buildSectionCard(
  //     title: DeviceDetailConstants.sectionTerminalDetails,
  //     icon: Icons.build_circle_outlined,
  //     child: LayoutBuilder(
  //       builder: (context, constraints) {
  //         final crossAxisCount = constraints.maxWidth > 900 ? 4 : (constraints.maxWidth > 600 ? 2 : 1);
  //         final itemWidth = (constraints.maxWidth - (crossAxisCount - 1) * 24) / crossAxisCount;
  //
  //         return Wrap(
  //           spacing: 24,
  //           runSpacing: 20,
  //           children: fields.map((f) => SizedBox(
  //             width: itemWidth,
  //             child: Column(
  //               crossAxisAlignment: CrossAxisAlignment.start,
  //               children: [
  //                 Text(
  //                   f.key,
  //                   style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Color(0xFF1E293B)),
  //                 ),
  //                 const SizedBox(height: 4),
  //                 Text(
  //                   f.value,
  //                   style: const TextStyle(fontSize: 12, color: Color(0xFF64748B)),
  //                 ),
  //               ],
  //             ),
  //           )).toList(),
  //         );
  //       },
  //     ),
  //   );
  // }

  Widget _buildAuditDetailsSection(List dynamicList) {
    return _buildSectionCard(
      title: DeviceDetailConstants.sectionAuditDetails,
      icon: Icons.show_chart_rounded,
      child: dynamicList.isEmpty
          ? const Text(
              DeviceDetailConstants.noAuditDetails,
              style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
            )
          : Column(
              children: dynamicList.map((item) {
                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.auditMessage,
                        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF1E293B)),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.timestamp,
                        style: const TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
    );
  }

   Widget _buildNetworkSection(DeviceOverviewModel overview) {
    final fields = [
      MapEntry(
        DeviceDetailConstants.fieldSimCardSN,
        overview.simCardSerialNumber,
      ),
      MapEntry(
        DeviceDetailConstants.fieldMobileNetworkOperator,
        overview.networkOperator,
      ),
      MapEntry(
        DeviceDetailConstants.fieldAPN,
        overview.apn,
      ),
      MapEntry(
        DeviceDetailConstants.fieldPhoneNumber,
        overview.phoneNumber,
      ),
    ];

    return _buildSectionCard(
      title: DeviceDetailConstants.sectionNetwork,
      icon: Icons.alt_route_outlined,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final fieldWidth = (constraints.maxWidth - 16) / 2;

          return Wrap(
            spacing: 16,
            runSpacing: 12,
            children: fields
                .map(
                  (field) => SizedBox(
                width: fieldWidth,
                child: _buildNetworkDetailField(
                  label: field.key,
                  value: field.value,
                ),
              ),
            )
                .toList(),
          );
        },
      ),
    );
  }

  Widget _buildNetworkDetailField({
    required String label,
    required String value,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
            color: Color(0xFF64748B),
          ),
        ),
        const SizedBox(height: 3),
        Text(
          value.isNotEmpty ? value : '-',
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w500,
            color: Color(0xFF0F172A),
            height: 1.3,
          ),
        ),
      ],
    );
  }


  Widget _buildLocationSection(DeviceOverviewModel overview) {
    return _buildSectionCard(
      title: DeviceDetailConstants.sectionLocation,
      child: _DeviceInteractiveMapWidget(
        latitudeStr: overview.latitude,
        longitudeStr: overview.longitude,
      ),
    );
  }

  Widget _buildCardMethodSection() {
    return _buildSectionCard(
      title: DeviceDetailConstants.sectionCardMethod,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 16),
        decoration: BoxDecoration(
          color: const Color(0xFFF8FAFC),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Text(
          DeviceDetailConstants.noCardData,
          style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
        ),
      ),
    );
  }

  Widget _buildGraphCard({
    required String title,
    required Map<String, double> dataMap,
    required Color lineColor,
  }) {
    return _buildSectionCard(
      title: title,
      child: SizedBox(
        height: 180,
        child: _buildLineChart(dataMap, lineColor),
      ),
    );
  }

  Widget _buildGraphCardWithFilter({
    required BuildContext context,
    required String title,
    required Map<String, double> dataMap,
    required String selectedFilter,
    required Color lineColor,
    required ValueChanged<String> onFilterChanged,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 13.5, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
              Container(
                height: 32,
                padding: const EdgeInsets.symmetric(horizontal: 10),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFCBD5E1)),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    value: selectedFilter,
                    icon: const Icon(Icons.keyboard_arrow_down_rounded, size: 18, color: Color(0xFF64748B)),
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: Color(0xFF334155)),
                    onChanged: (val) {
                      if (val != null) onFilterChanged(val);
                    },
                    items: const [
                      DropdownMenuItem(value: 'last_week', child: Text('Last week')),
                      DropdownMenuItem(value: 'last_month', child: Text('Last month')),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 180,
            child: _buildLineChart(dataMap, lineColor),
          ),
        ],
      ),
    );
  }

  Widget _buildLineChart(Map<String, double> dataMap, Color lineColor) {
    if (dataMap.isEmpty) {
      return const Center(
        child: Text('No chart data available', style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8))),
      );
    }

    final keys = dataMap.keys.toList();
    final spots = <FlSpot>[];
    for (int i = 0; i < keys.length; i++) {
      spots.add(FlSpot(i.toDouble(), dataMap[keys[i]] ?? 0.0));
    }

    return LineChart(
      LineChartData(
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          getDrawingHorizontalLine: (value) => FlLine(
            color: const Color(0xFFE2E8F0),
            strokeWidth: 1,
          ),
        ),
        titlesData: FlTitlesData(
          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
          leftTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 32,
              getTitlesWidget: (value, meta) {
                return Text(
                  value.toInt().toString(),
                  style: const TextStyle(fontSize: 10, color: Color(0xFF94A3B8)),
                );
              },
            ),
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 28,
              getTitlesWidget: (value, meta) {
                final index = value.toInt();
                if (index >= 0 && index < keys.length) {
                  final formattedDate = _formatGraphDateLabel(keys[index]);
                  return Padding(
                    padding: const EdgeInsets.only(top: 6),
                    child: Text(
                      formattedDate,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w500,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  );
                }
                return const SizedBox.shrink();
              },
            ),
          ),
        ),
        borderData: FlBorderData(
          show: true,
          border: const Border(
            bottom: BorderSide(color: Color(0xFFCBD5E1), width: 1),
            left: BorderSide(color: Color(0xFFCBD5E1), width: 1),
          ),
        ),
        lineBarsData: [
          LineChartBarData(
            spots: spots,
            isCurved: true,
            color: lineColor,
            barWidth: 2,
            isStrokeCapRound: true,
            dotData: FlDotData(
              show: true,
              getDotPainter: (spot, percent, barData, index) => FlDotCirclePainter(
                radius: 3,
                color: Colors.white,
                strokeWidth: 2,
                strokeColor: lineColor,
              ),
            ),
            belowBarData: BarAreaData(
              show: true,
              color: lineColor.withValues(alpha: 0.06),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionCard({
    required String title,
    IconData? icon,
    required Widget child,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (icon != null) ...[
                Icon(icon, size: 17, color: AppTheme.primaryBlue),
                const SizedBox(width: 7),
              ],
              Text(
                title,
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
              ),
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget _buildAcquirersTab(DeviceDetailLoaded state) {
    if (state.isAcquirersLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 60),
        child: CustomLoader(size: 64),
      );
    }

    final list = state.acquirersList;
    if (list.isEmpty) {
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
          DeviceDetailConstants.noAcquirerData,
          style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
        ),
      );
    }

    return Column(
      children: list.map((DeviceAssociatedAcquirerModel item) {
        return Container(
          width: double.infinity,
          margin: const EdgeInsets.only(bottom: 8),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      item.ppName.isNotEmpty ? item.ppName : 'Acquirer',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: const Color(0xFFECFDF5),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFA7F3D0)),
                    ),
                    child: Text(
                      item.status == 'A' ? 'ACTIVE' : (item.status.isNotEmpty ? item.status : 'ACTIVE'),
                      style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.bold, color: Color(0xFF059669)),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),
              Text('Protocol: ${item.serviceDataProtocol} • Auth: ${item.serviceAuthType}', style: const TextStyle(fontSize: 12, color: Color(0xFF64748B))),
              const SizedBox(height: 2),
              Text('${item.address}, ${item.city}, ${item.state}, ${item.country} - ${item.pinCode}', style: const TextStyle(fontSize: 11.5, color: Color(0xFF64748B))),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildHeartBeatTab(DeviceDetailLoaded state) {
    if (state.isHeartBeatLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 60),
        child: CustomLoader(size: 64),
      );
    }

    final list = state.heartBeatList;
    if (list.isEmpty) {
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
          DeviceDetailConstants.noHeartBeatData,
          style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
        ),
      );
    }

    return Column(
      children: list.map((item) => _buildHeartBeatCard(item)).toList(),
    );
  }

  Widget _buildHeartBeatCard(DeviceHeartBeatReportModel item) {
    final model = item.model.isNotEmpty
        ? item.model
        : (widget.device.modelName.isNotEmpty ? widget.device.modelName : 'A99');
    final store = item.storeName.isNotEmpty ? item.storeName : 'Hitechcitystore';
    final appVersion = item.appVersion.isNotEmpty ? item.appVersion : '1.0.5';
    final osVersion = item.osVersion.isNotEmpty ? item.osVersion : '12';
    final dateStr = item.createdTs > 0
        ? _formatTimestamp(item.createdTs)
        : widget.device.formattedCreatedDate.replaceAll('\n', ', ');

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.schedule_rounded, size: 14, color: Color(0xFF64748B)),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  '${DeviceDetailConstants.labelUpdated}: $dateStr',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF475569),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFE8F5E9),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  item.deviceStatus.isNotEmpty
                      ? (item.deviceStatus == 'ACTIVE' ? 'Active' : item.deviceStatus)
                      : 'Active',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2E7D32),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),

          // 2. 2x2 Grid of Fields
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Top-Left: App Version
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.sort_by_alpha_rounded, size: 20, color: Color(0xFF2563EB)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            DeviceDetailConstants.labelAppVersion,
                            style: TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            appVersion,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A), fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Top-Right: Store Name
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.storefront_rounded, size: 20, color: Color(0xFF2563EB)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            DeviceDetailConstants.labelStoreName,
                            style: TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            store,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A), fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Bottom-Left: OS Version
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.android_rounded, size: 20, color: Color(0xFF2563EB)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            DeviceDetailConstants.labelOsVersion,
                            style: TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            osVersion,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A), fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // Bottom-Right: Model
              Expanded(
                child: Row(
                  children: [
                    const Icon(Icons.phone_android_rounded, size: 20, color: Color(0xFF2563EB)),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            DeviceDetailConstants.labelModel,
                            style: TextStyle(fontSize: 11, color: Color(0xFF64748B), fontWeight: FontWeight.w500),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            model,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, color: Color(0xFF0F172A), fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          const Divider(color: Color(0xFFF1F5F9), height: 1),
          const SizedBox(height: 8),

          // 3. Stats Row (5 columns, NO background colors, NO circle avatars, standard text and icons)
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                // 1. Battery Level
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DeviceDetailConstants.labelBatteryLevel,
                        style: TextStyle(fontSize: 9, color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(Icons.battery_charging_full_rounded, size: 12, color: Color(0xFF64748B)),
                          SizedBox(width: 3),
                          Text(
                            '${item.batteryStatus}%',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // 2. CPU Usage
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DeviceDetailConstants.labelCpuUsage,
                        style: TextStyle(fontSize: 9, color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(Icons.speed_rounded, size: 12, color: Color(0xFF64748B)),
                          SizedBox(width: 3),
                          Text(
                            '${item.cpuUsage}%',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // 3. RAM Usage
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DeviceDetailConstants.labelRamUsage,
                        style: TextStyle(fontSize: 9, color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [

                          Icon(Icons.memory_rounded, size: 12, color: Color(0xFF64748B)),
                          SizedBox(width: 3),
                          Text(
                            '${item.ramUsage}MB',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // 4. Signal
                Padding(
                  padding: const EdgeInsets.only(right: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DeviceDetailConstants.labelSignal,
                        style: TextStyle(fontSize: 9, color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: const [
                          Icon(Icons.signal_cellular_alt_rounded, size: 12, color: Color(0xFF64748B)),
                          SizedBox(width: 3),
                          Icon(Icons.check_circle_rounded, size: 14, color: Color(0xFF10B981)),
                          SizedBox(width: 4),
                          Text(
                            'Good',
                            style: TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF10B981)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // 5. Network Traffic
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        DeviceDetailConstants.labelNetworkTraffic,
                        style: TextStyle(fontSize: 9, color: Color(0xFF64748B)),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(Icons.swap_vert_rounded, size: 12, color: Color(0xFF64748B)),
                          SizedBox(width: 3),
                          Text(
                            '${item.networkTraffic}',
                            style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold, color: Color(0xFF0F172A)),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInstalledAppsTab(DeviceDetailLoaded state) {
    if (state.isHeartBeatLoading) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 48),
        child: CustomLoader(size: 64),
      );
    }

    final appsList = state.heartBeatList.isNotEmpty && state.heartBeatList.first.installedAppsList.isNotEmpty
        ? state.heartBeatList.first.installedAppsList
        : state.overview.installedAppsList;

    if (appsList.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(28),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFE2E8F0)),
        ),
        child: const Text(
          DeviceDetailConstants.noInstalledAppsData,
          style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
        ),
      );
    }

    return Column(
      children: appsList.map((app) => _buildInstalledAppCard(app)).toList(),
    );
  }

  Widget _buildInstalledAppCard(InstalledAppItemModel app) {
    final isSystem = app.appType.toLowerCase().contains('system') ||
        app.appName.toLowerCase().contains('cutout');
    final badgeText = isSystem ? 'System' : 'Manual';
    final iconColor = isSystem ? const Color(0xFF16A34A) : AppTheme.primaryBlue;
    final iconBgColor =
        isSystem ? const Color(0xFFF0FDF4) : const Color(0xFFEFF6FF);
    final iconBorderColor =
        isSystem ? const Color(0xFFBBF7D0) : const Color(0xFFBFDBFE);

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: iconBgColor,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: iconBorderColor),
                ),
                child: Icon(Icons.android_rounded, size: 22, color: iconColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      app.appName.isNotEmpty ? app.appName : 'App',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      app.packageName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF64748B),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFF8FAFC),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: const Color(0xFFE2E8F0)),
                ),
                child: Text(
                  badgeText,
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w600,
                    color: Color(0xFF475569),
                  ),
                ),
              ),
            ],
          ),
          const Divider(color: Color(0xFFF1F5F9), height: 14),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              Text('Size: ${app.appSize}', style: const TextStyle(fontSize: 11.5, color: Color(0xFF475569), fontWeight: FontWeight.w500)),
              Text('Ver: ${app.appVersion}', style: const TextStyle(fontSize: 11.5, color: Color(0xFF475569), fontWeight: FontWeight.w500)),
              Text('Built: ${app.buildNumber.isNotEmpty ? app.buildNumber : '1'}', style: const TextStyle(fontSize: 11.5, color: Color(0xFF475569), fontWeight: FontWeight.w500)),
              Text('Date: ${app.installedDate.isNotEmpty ? app.installedDate.split(' ').first : '01/01/2009'}', style: const TextStyle(fontSize: 11.5, color: Color(0xFF475569), fontWeight: FontWeight.w500)),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTransactionsTab(
    BuildContext context,
    DeviceDetailLoaded state,
  ) {
    final cubit = context.read<DeviceDetailCubit>();
    const ranges = [
      ('1h', '1H'),
      ('24h', '24H'),
      ('7d', '7D'),
      ('30d', '30D'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  '${state.transactionsTotalCount} Transaction${state.transactionsTotalCount == 1 ? '' : 's'}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF0F172A),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              for (final (value, label) in ranges) ...[
                InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: state.isTransactionsLoading
                      ? null
                      : () => cubit.fetchTransactions(
                            serialNumber: widget.device.serialNumber,
                            tid: widget.device.terminalId,
                            range: value,
                          ),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: state.transactionsRange == value
                          ? AppTheme.primaryBlue
                          : const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: state.transactionsRange == value
                            ? AppTheme.primaryBlue
                            : const Color(0xFFE2E8F0),
                      ),
                    ),
                    child: Text(
                      label,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                        color: state.transactionsRange == value
                            ? Colors.white
                            : const Color(0xFF475569),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 4),
              ],
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: state.isTransactionsLoading
                    ? null
                    : () => cubit.fetchTransactions(
                          serialNumber: widget.device.serialNumber,
                          tid: widget.device.terminalId,
                        ),
                child: Container(
                  padding: const EdgeInsets.all(5),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: const Color(0xFFE2E8F0)),
                  ),
                  child: const Icon(
                    Icons.refresh_rounded,
                    size: 16,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        if (state.isTransactionsLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 48),
            child: CustomLoader(size: 64),
          )
        else if (state.transactionsError != null &&
            state.transactionsList.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: [
                Text(
                  state.transactionsError!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: Color(0xFFEF4444),
                  ),
                ),
                const SizedBox(height: 10),
                OutlinedButton.icon(
                  onPressed: () => cubit.fetchTransactions(
                    serialNumber: widget.device.serialNumber,
                    tid: widget.device.terminalId,
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Retry'),
                ),
              ],
            ),
          )
        else if (state.transactionsList.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(28),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: const Text(
              DeviceDetailConstants.noTransactionsData,
              style: TextStyle(fontSize: 13, color: Color(0xFF64748B)),
            ),
          )
        else ...[
          ...state.transactionsList.map(
            (txn) => _DeviceTransactionCard(txn: txn),
          ),
          if (state.transactionsList.length < state.transactionsTotalCount)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Center(
                child: state.isTransactionsLoadingMore
                    ? const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: CustomDualRingLoader(size: 32),
                      )
                    : OutlinedButton(
                        onPressed: () => cubit.fetchTransactions(
                          serialNumber: widget.device.serialNumber,
                          tid: widget.device.terminalId,
                          loadMore: true,
                        ),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppTheme.primaryBlue,
                          side: const BorderSide(color: Color(0xFFBFDBFE)),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: const Text(
                          DeviceDetailConstants.labelLoadMore,
                          style: TextStyle(
                            fontSize: 12.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
              ),
            ),
        ],
      ],
    );
  }

  Widget _buildTabPlaceholder(int tabIndex) {
    final names = ['Overview', 'Acquirer', 'Transactions', 'HeartBeat', 'Installed Apps'];
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Text(
        'No data available for ${names[tabIndex]}',
        style: const TextStyle(fontSize: 13, color: Color(0xFF64748B)),
      ),
    );
  }
}

class _DeviceTransactionCard extends StatelessWidget {
  final DeviceTransactionItemModel txn;

  const _DeviceTransactionCard({required this.txn});

  @override
  Widget build(BuildContext context) {
    final isApproved = txn.isApproved;
    final statusColor =
        isApproved ? const Color(0xFF16A34A) : const Color(0xFFEF4444);
    final statusBg =
        isApproved ? const Color(0xFFF0FDF4) : const Color(0xFFFEF2F2);
    final statusBorder =
        isApproved ? const Color(0xFFBBF7D0) : const Color(0xFFFECACA);

    final details = <(String, String)>[
      if (txn.ppTxnRrn.isNotEmpty)
        (DeviceDetailConstants.labelRrn, txn.ppTxnRrn),
      if (txn.stanNo.isNotEmpty)
        (DeviceDetailConstants.labelStan, txn.stanNo),
      if (txn.ppAuthCode.isNotEmpty)
        (DeviceDetailConstants.labelAuthCode, txn.ppAuthCode),
      if (txn.invoiceNumber.isNotEmpty)
        (DeviceDetailConstants.labelInvoice, txn.invoiceNumber),
      if (txn.accLast4.isNotEmpty)
        (DeviceDetailConstants.labelCard, txn.maskedCard),
      if (txn.ppResponseCode.isNotEmpty)
        (DeviceDetailConstants.labelRespCode, txn.ppResponseCode),
    ];

    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: const Color(0xFFEFF6FF),
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: const Color(0xFFBFDBFE)),
                ),
                child: Text(
                  txn.transType.isNotEmpty ? txn.transType : 'TXN',
                  style: const TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.primaryBlue,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  txn.formattedDate,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF64748B),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                txn.txnAmount.toStringAsFixed(2),
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: statusBg,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: statusBorder),
                ),
                child: Text(
                  txn.transactionStatus.isNotEmpty
                      ? txn.transactionStatus
                      : '-',
                  style: TextStyle(
                    fontSize: 10.5,
                    fontWeight: FontWeight.w700,
                    color: statusColor,
                  ),
                ),
              ),
            ],
          ),
          if (details.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
              decoration: BoxDecoration(
                color: const Color(0xFFF8FAFC),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Wrap(
                spacing: 14,
                runSpacing: 6,
                children: details.map((entry) {
                  return RichText(
                    text: TextSpan(
                      style: const TextStyle(fontSize: 11),
                      children: [
                        TextSpan(
                          text: '${entry.$1}: ',
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        TextSpan(
                          text: entry.$2,
                          style: const TextStyle(
                            color: Color(0xFF0F172A),
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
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
}

class _OnlineStatusBadge extends StatelessWidget {
  final String onlineStatus;
  final bool isLoading;

  const _OnlineStatusBadge({
    required this.onlineStatus,
    this.isLoading = false,
  });

  @override
  Widget build(BuildContext context) {
    final normalized = onlineStatus.trim().toUpperCase();
    if (isLoading && normalized.isEmpty) {
      return const SizedBox.shrink();
    }

    final isOnline = normalized == 'ONLINE' || normalized == 'CONNECTED';
    final badgeLabel = isOnline
        ? DeviceDetailConstants.onlineBadge
        : DeviceDetailConstants.offlineBadge;
    final bgColor =
        isOnline ? const Color(0xFFF0FDF4) : const Color(0xFFFEF2F2);
    final borderColor =
        isOnline ? const Color(0xFFBBF7D0) : const Color(0xFFFECACA);
    final fgColor =
        isOnline ? const Color(0xFF16A34A) : const Color(0xFFEF4444);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5,
            height: 5,
            decoration: BoxDecoration(
              color: fgColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 5),
          Text(
            badgeLabel,
            style: TextStyle(
              fontSize: 10.5,
              fontWeight: FontWeight.bold,
              color: fgColor,
            ),
          ),
        ],
      ),
    );
  }
}

class _DeviceInteractiveMapWidget extends StatefulWidget {
  final String latitudeStr;
  final String longitudeStr;

  const _DeviceInteractiveMapWidget({
    required this.latitudeStr,
    required this.longitudeStr,
  });

  @override
  State<_DeviceInteractiveMapWidget> createState() => _DeviceInteractiveMapWidgetState();
}

class _DeviceInteractiveMapWidgetState extends State<_DeviceInteractiveMapWidget> {
  final MapController _mapController = MapController();
  LatLng _center = const LatLng(6.5244, 3.3792);
  double _currentZoom = 13.0;

  @override
  void initState() {
    super.initState();
    _updateCenter();
  }

  @override
  void didUpdateWidget(covariant _DeviceInteractiveMapWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.latitudeStr != widget.latitudeStr ||
        oldWidget.longitudeStr != widget.longitudeStr) {
      _updateCenter();
    }
  }

  void _updateCenter() {
    final lat = double.tryParse(widget.latitudeStr) ?? 0.0;
    final lng = double.tryParse(widget.longitudeStr) ?? 0.0;

    if (lat != 0.0 || lng != 0.0) {
      _center = LatLng(lat, lng);
    } else {
      _center = const LatLng(6.5244, 3.3792);
    }
  }

  @override
  void dispose() {
    _mapController.dispose();
    super.dispose();
  }

  void _zoomIn() {
    setState(() {
      _currentZoom = (_currentZoom + 1.0).clamp(3.0, 18.0);
      _mapController.move(_center, _currentZoom);
    });
  }

  void _zoomOut() {
    setState(() {
      _currentZoom = (_currentZoom - 1.0).clamp(3.0, 18.0);
      _mapController.move(_center, _currentZoom);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 300,
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0xFFCBD5E1)),
      ),
      child: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: _center,
              initialZoom: _currentZoom,
              onPositionChanged: (position, hasGesture) {
                if (hasGesture && position.center != null) {
                  _center = position.center!;
                  _currentZoom = position.zoom ?? _currentZoom;
                }
              },
            ),
            children: [
              TileLayer(
                urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                userAgentPackageName: 'com.gtms.tms',
              ),
              MarkerLayer(
                markers: [
                  Marker(
                    point: _center,
                    width: 48,
                    height: 48,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 8,
                            offset: Offset(0, 3),
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.location_on_rounded,
                        color: Color(0xFFEF4444),
                        size: 32,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // Zoom In (+) and Zoom Out (-) Control Buttons
          Positioned(
            right: 14,
            top: 14,
            child: Column(
              children: [
                _buildZoomButton(
                  icon: Icons.add_rounded,
                  tooltip: 'Zoom In',
                  onTap: _zoomIn,
                ),
                const SizedBox(height: 6),
                _buildZoomButton(
                  icon: Icons.remove_rounded,
                  tooltip: 'Zoom Out',
                  onTap: _zoomOut,
                ),
              ],
            ),
          ),

          // Dynamic Location Map Badge Overlay
          Positioned(
            left: 14,
            bottom: 14,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: const Color(0xFFE2E8F0)),
                boxShadow: const [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(Icons.my_location_rounded, size: 14, color: Color(0xFF2563EB)),
                  const SizedBox(width: 6),
                  Text(
                    'Lat: ${_center.latitude.toStringAsFixed(5)}, Lon: ${_center.longitude.toStringAsFixed(5)}',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildZoomButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onTap,
  }) {
    return Material(
      color: Colors.white,
      elevation: 3,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Icon(icon, size: 20, color: const Color(0xFF1E293B)),
        ),
      ),
    );
  }
}
