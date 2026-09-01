import '../../data/models/device_search_report_model.dart';

abstract class DeviceSearchReportState {
  const DeviceSearchReportState();
}

class DeviceSearchReportInitial extends DeviceSearchReportState {}

class DeviceSearchReportLoading extends DeviceSearchReportState {}

class DeviceSearchReportLoaded extends DeviceSearchReportState {
  final List<DeviceSearchReportModel> allReports;
  final List<DeviceSearchReportModel> displayedReports;
  final String searchQuery;
  final Set<String> visibleColumns;
  final bool hasReachedMax;
  final bool isLoadingMore;

  static const Set<String> defaultColumns = {
    'Serial Number',
    'Merchant Name',
    'Store Name',
    'Model Name',
    'Terminal Id',
    'Online Status',
    'Last Connected Time',
    'OS Version',
    'Battery Status',
  };

  const DeviceSearchReportLoaded({
    required this.allReports,
    required this.displayedReports,
    this.searchQuery = '',
    this.visibleColumns = defaultColumns,
    this.hasReachedMax = false,
    this.isLoadingMore = false,
  });

  DeviceSearchReportLoaded copyWith({
    List<DeviceSearchReportModel>? allReports,
    List<DeviceSearchReportModel>? displayedReports,
    String? searchQuery,
    Set<String>? visibleColumns,
    bool? hasReachedMax,
    bool? isLoadingMore,
  }) {
    return DeviceSearchReportLoaded(
      allReports: allReports ?? this.allReports,
      displayedReports: displayedReports ?? this.displayedReports,
      searchQuery: searchQuery ?? this.searchQuery,
      visibleColumns: visibleColumns ?? this.visibleColumns,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class DeviceSearchReportError extends DeviceSearchReportState {
  final String message;
  const DeviceSearchReportError(this.message);
}
