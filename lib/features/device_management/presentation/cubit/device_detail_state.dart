import '../../data/models/device_associated_acquirer_model.dart';
import '../../data/models/device_audit_report_model.dart';
import '../../data/models/device_heartbeat_report_model.dart';
import '../../data/models/device_overview_model.dart';

abstract class DeviceDetailState {}

class DeviceDetailInitial extends DeviceDetailState {}

class DeviceDetailLoading extends DeviceDetailState {}

class DeviceDetailLoaded extends DeviceDetailState {
  final DeviceOverviewModel overview;
  final List<DeviceAuditItemModel> auditList;
  final List<DeviceAssociatedAcquirerModel> acquirersList;
  final List<DeviceHeartBeatReportModel> heartBeatList;
  final Map<String, double> trafficGraph;
  final Map<String, double> activityGraph;
  final Map<String, double> signalGraph;
  final int selectedTab;
  final String trafficSortBy;
  final String signalSortBy;
  final bool isAcquirersLoading;
  final bool isHeartBeatLoading;

  DeviceDetailLoaded({
    required this.overview,
    required this.auditList,
    this.acquirersList = const [],
    this.heartBeatList = const [],
    required this.trafficGraph,
    required this.activityGraph,
    required this.signalGraph,
    this.selectedTab = 0,
    this.trafficSortBy = 'last_week',
    this.signalSortBy = 'last_week',
    this.isAcquirersLoading = false,
    this.isHeartBeatLoading = false,
  });

  DeviceDetailLoaded copyWith({
    DeviceOverviewModel? overview,
    List<DeviceAuditItemModel>? auditList,
    List<DeviceAssociatedAcquirerModel>? acquirersList,
    List<DeviceHeartBeatReportModel>? heartBeatList,
    Map<String, double>? trafficGraph,
    Map<String, double>? activityGraph,
    Map<String, double>? signalGraph,
    int? selectedTab,
    String? trafficSortBy,
    String? signalSortBy,
    bool? isAcquirersLoading,
    bool? isHeartBeatLoading,
  }) {
    return DeviceDetailLoaded(
      overview: overview ?? this.overview,
      auditList: auditList ?? this.auditList,
      acquirersList: acquirersList ?? this.acquirersList,
      heartBeatList: heartBeatList ?? this.heartBeatList,
      trafficGraph: trafficGraph ?? this.trafficGraph,
      activityGraph: activityGraph ?? this.activityGraph,
      signalGraph: signalGraph ?? this.signalGraph,
      selectedTab: selectedTab ?? this.selectedTab,
      trafficSortBy: trafficSortBy ?? this.trafficSortBy,
      signalSortBy: signalSortBy ?? this.signalSortBy,
      isAcquirersLoading: isAcquirersLoading ?? this.isAcquirersLoading,
      isHeartBeatLoading: isHeartBeatLoading ?? this.isHeartBeatLoading,
    );
  }
}

class DeviceDetailError extends DeviceDetailState {
  final String message;

  DeviceDetailError(this.message);
}
