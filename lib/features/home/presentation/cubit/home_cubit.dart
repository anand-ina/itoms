import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/i_home_repository.dart';
import 'home_state.dart';

class HomeCubit extends Cubit<HomeState> {
  final IHomeRepository homeRepository;

  HomeCubit({required this.homeRepository}) : super(HomeInitial());

  Future<void> fetchDashboardData({String sortBy = 'last_week'}) async {
    emit(HomeLoading());
    try {
      final results = await Future.wait([
        homeRepository.fetchUserDetails(),
        homeRepository.getAllCounts(),
        homeRepository.getModelsNameAndCountReport(),
        homeRepository.getNewlyActivatedDevicesReport(sortBy: sortBy),
        homeRepository.getDeviceOnlineReport(sortBy: sortBy),
      ]);

      emit(
        HomeLoaded(
          userDetails: results[0] as dynamic,
          counts: results[1] as dynamic,
          modelReport: results[2] as dynamic,
          newlyActivatedReport: results[3] as dynamic,
          onlineReport: results[4] as dynamic,
          selectedFilter: sortBy,
          isChartLoading: false,
        ),
      );
    } catch (e) {
      emit(HomeError(e.toString().replaceAll('AppException:', '').trim()));
    }
  }

  Future<void> updateInsightsFilter(String sortBy) async {
    final currentState = state;
    if (currentState is HomeLoaded) {
      // Instantly update selectedFilter and show chart loader
      emit(currentState.copyWith(selectedFilter: sortBy, isChartLoading: true));
      try {
        final results = await Future.wait([
          homeRepository.getNewlyActivatedDevicesReport(sortBy: sortBy),
          homeRepository.getDeviceOnlineReport(sortBy: sortBy),
        ]);

        emit(
          currentState.copyWith(
            newlyActivatedReport: results[0] as dynamic,
            onlineReport: results[1] as dynamic,
            selectedFilter: sortBy,
            isChartLoading: false,
          ),
        );
      } catch (e) {
        emit(currentState.copyWith(isChartLoading: false));
      }
    }
  }
}
