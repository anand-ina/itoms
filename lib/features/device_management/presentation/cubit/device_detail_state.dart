import '../../data/models/device_associated_acquirer_model.dart';
import '../../data/models/device_audit_report_model.dart';
import '../../data/models/device_heartbeat_report_model.dart';
import '../../data/models/device_overview_model.dart';
import '../../data/models/device_transaction_model.dart';

abstract class DeviceDetailState {}

class DeviceDetailInitial extends DeviceDetailState {}

class DeviceDetailLoading extends DeviceDetailState {}

class DeviceDetailLoaded extends DeviceDetailState {
  final DeviceOverviewModel overview;
  final List<DeviceAuditItemModel> auditList;
  final List<DeviceAssociatedAcquirerModel> acquirersList;
  final List<DeviceHeartBeatReportModel> heartBeatList;
  final List<DeviceTransactionItemModel> transactionsList;
  final int transactionsTotalCount;
  final int transactionsPage;
  final String transactionsRange;
  final bool hasLoadedTransactions;
  final Map<String, double> trafficGraph;
  final Map<String, double> activityGraph;
  final Map<String, double> signalGraph;
  final int selectedTab;
  final String trafficSortBy;
  final String signalSortBy;
  final bool isAcquirersLoading;
  final bool isHeartBeatLoading;
  final bool isTransactionsLoading;
  final bool isTransactionsLoadingMore;
  final String? transactionsError;

  DeviceDetailLoaded({
    required this.overview,
    required this.auditList,
    this.acquirersList = const [],
    this.heartBeatList = const [],
    this.transactionsList = const [],
    this.transactionsTotalCount = 0,
    this.transactionsPage = 0,
    this.transactionsRange = '24h',
    this.hasLoadedTransactions = false,
    required this.trafficGraph,
    required this.activityGraph,
    required this.signalGraph,
    this.selectedTab = 0,
    this.trafficSortBy = 'last_week',
    this.signalSortBy = 'last_week',
    this.isAcquirersLoading = false,
    this.isHeartBeatLoading = false,
    this.isTransactionsLoading = false,
    this.isTransactionsLoadingMore = false,
    this.transactionsError,
  });

  DeviceDetailLoaded copyWith({
    DeviceOverviewModel? overview,
    List<DeviceAuditItemModel>? auditList,
    List<DeviceAssociatedAcquirerModel>? acquirersList,
    List<DeviceHeartBeatReportModel>? heartBeatList,
    List<DeviceTransactionItemModel>? transactionsList,
    int? transactionsTotalCount,
    int? transactionsPage,
    String? transactionsRange,
    bool? hasLoadedTransactions,
    Map<String, double>? trafficGraph,
    Map<String, double>? activityGraph,
    Map<String, double>? signalGraph,
    int? selectedTab,
    String? trafficSortBy,
    String? signalSortBy,
    bool? isAcquirersLoading,
    bool? isHeartBeatLoading,
    bool? isTransactionsLoading,
    bool? isTransactionsLoadingMore,
    String? transactionsError,
    bool clearTransactionsError = false,
  }) {
    return DeviceDetailLoaded(
      overview: overview ?? this.overview,
      auditList: auditList ?? this.auditList,
      acquirersList: acquirersList ?? this.acquirersList,
      heartBeatList: heartBeatList ?? this.heartBeatList,
      transactionsList: transactionsList ?? this.transactionsList,
      transactionsTotalCount:
          transactionsTotalCount ?? this.transactionsTotalCount,
      transactionsPage: transactionsPage ?? this.transactionsPage,
      transactionsRange: transactionsRange ?? this.transactionsRange,
      hasLoadedTransactions:
          hasLoadedTransactions ?? this.hasLoadedTransactions,
      trafficGraph: trafficGraph ?? this.trafficGraph,
      activityGraph: activityGraph ?? this.activityGraph,
      signalGraph: signalGraph ?? this.signalGraph,
      selectedTab: selectedTab ?? this.selectedTab,
      trafficSortBy: trafficSortBy ?? this.trafficSortBy,
      signalSortBy: signalSortBy ?? this.signalSortBy,
      isAcquirersLoading: isAcquirersLoading ?? this.isAcquirersLoading,
      isHeartBeatLoading: isHeartBeatLoading ?? this.isHeartBeatLoading,
      isTransactionsLoading:
          isTransactionsLoading ?? this.isTransactionsLoading,
      isTransactionsLoadingMore:
          isTransactionsLoadingMore ?? this.isTransactionsLoadingMore,
      transactionsError: clearTransactionsError
          ? null
          : (transactionsError ?? this.transactionsError),
    );
  }
}

class DeviceDetailError extends DeviceDetailState {
  final String message;

  DeviceDetailError(this.message);
}
