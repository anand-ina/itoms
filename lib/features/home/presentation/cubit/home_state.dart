import 'package:equatable/equatable.dart';
import '../../data/models/user_details_model.dart';
import '../../data/models/counts_model.dart';
import '../../data/models/model_count_report_model.dart';
import '../../data/models/report_chart_model.dart';

abstract class HomeState extends Equatable {
  const HomeState();

  @override
  List<Object?> get props => [];
}

class HomeInitial extends HomeState {}

class HomeLoading extends HomeState {}

class HomeLoaded extends HomeState {
  final UserDetailsModel userDetails;
  final CountsModel counts;
  final ModelCountReportModel modelReport;
  final ReportChartData newlyActivatedReport;
  final ReportChartData onlineReport;
  final String selectedFilter;
  final bool isChartLoading;

  const HomeLoaded({
    required this.userDetails,
    required this.counts,
    required this.modelReport,
    required this.newlyActivatedReport,
    required this.onlineReport,
    this.selectedFilter = 'last_week',
    this.isChartLoading = false,
  });

  HomeLoaded copyWith({
    UserDetailsModel? userDetails,
    CountsModel? counts,
    ModelCountReportModel? modelReport,
    ReportChartData? newlyActivatedReport,
    ReportChartData? onlineReport,
    String? selectedFilter,
    bool? isChartLoading,
  }) {
    return HomeLoaded(
      userDetails: userDetails ?? this.userDetails,
      counts: counts ?? this.counts,
      modelReport: modelReport ?? this.modelReport,
      newlyActivatedReport: newlyActivatedReport ?? this.newlyActivatedReport,
      onlineReport: onlineReport ?? this.onlineReport,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      isChartLoading: isChartLoading ?? this.isChartLoading,
    );
  }

  @override
  List<Object?> get props => [
        userDetails,
        counts,
        modelReport,
        newlyActivatedReport,
        onlineReport,
        selectedFilter,
        isChartLoading,
      ];
}

class HomeError extends HomeState {
  final String message;

  const HomeError(this.message);

  @override
  List<Object?> get props => [message];
}
