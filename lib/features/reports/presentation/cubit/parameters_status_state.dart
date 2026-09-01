import '../../data/models/device_parameter_status_report_model.dart';

abstract class ParametersStatusState {
  const ParametersStatusState();
}

class ParametersStatusInitial extends ParametersStatusState {}

class ParametersStatusLoading extends ParametersStatusState {}

class ParametersStatusLoaded extends ParametersStatusState {
  final List<DeviceParameterStatusReportModel> allReports;
  final List<DeviceParameterStatusReportModel> displayedReports;
  final String searchQuery;
  final Set<String> visibleColumns;
  final bool hasReachedMax;
  final bool isLoadingMore;

  static const Set<String> defaultColumns = {
    'Serial Number',
    'Merchant Name',
    'Store Name',
    'Model Name',
    'Job Status',
    'Valid From',
    'Valid Up To',
    'Error Message',
  };

  const ParametersStatusLoaded({
    required this.allReports,
    required this.displayedReports,
    this.searchQuery = '',
    this.visibleColumns = defaultColumns,
    this.hasReachedMax = false,
    this.isLoadingMore = false,
  });

  ParametersStatusLoaded copyWith({
    List<DeviceParameterStatusReportModel>? allReports,
    List<DeviceParameterStatusReportModel>? displayedReports,
    String? searchQuery,
    Set<String>? visibleColumns,
    bool? hasReachedMax,
    bool? isLoadingMore,
  }) {
    return ParametersStatusLoaded(
      allReports: allReports ?? this.allReports,
      displayedReports: displayedReports ?? this.displayedReports,
      searchQuery: searchQuery ?? this.searchQuery,
      visibleColumns: visibleColumns ?? this.visibleColumns,
      hasReachedMax: hasReachedMax ?? this.hasReachedMax,
      isLoadingMore: isLoadingMore ?? this.isLoadingMore,
    );
  }
}

class ParametersStatusError extends ParametersStatusState {
  final String message;
  const ParametersStatusError(this.message);
}
