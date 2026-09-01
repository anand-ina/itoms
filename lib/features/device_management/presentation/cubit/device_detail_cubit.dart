import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/i_device_detail_repository.dart';
import 'device_detail_state.dart';

class DeviceDetailCubit extends Cubit<DeviceDetailState> {
  final IDeviceDetailRepository repository;

  DeviceDetailCubit({required this.repository}) : super(DeviceDetailInitial());

  Future<void> fetchDeviceDetails({
    required String serialNumber,
    required String deviceId,
  }) async {
    emit(DeviceDetailLoading());
    try {
      final results = await Future.wait([
        repository.fetchDeviceOverview(serialNumber),
        repository.fetchDeviceAuditReport(deviceId),
        repository.fetchTrafficGraphReport(serialNumber),
        repository.fetchActivityGraphReport(serialNumber),
        repository.fetchSignalStrengthReport(serialNumber),
      ]);

      emit(DeviceDetailLoaded(
        overview: results[0] as dynamic,
        auditList: results[1] as dynamic,
        trafficGraph: results[2] as dynamic,
        activityGraph: results[3] as dynamic,
        signalGraph: results[4] as dynamic,
      ));
    } catch (e) {
      emit(DeviceDetailError(
        e.toString().replaceAll('AppException:', '').replaceAll('Exception:', '').trim(),
      ));
    }
  }

  void changeTab(int index, {required String deviceId, required String serialNumber}) {
    if (state is DeviceDetailLoaded) {
      final currentState = state as DeviceDetailLoaded;
      emit(currentState.copyWith(selectedTab: index));

      // Fetch Acquirers if Tab 1 (Acquirer) selected
      if (index == 1 && currentState.acquirersList.isEmpty) {
        fetchAcquirers(deviceId);
      }
      // Fetch HeartBeat reports if Tab 3 (HeartBeat) or Tab 4 (Installed Apps) selected
      if ((index == 3 || index == 4) && currentState.heartBeatList.isEmpty) {
        fetchHeartBeatReport(serialNumber);
      }
    }
  }

  Future<void> fetchAcquirers(String deviceId) async {
    if (state is DeviceDetailLoaded) {
      final currentState = state as DeviceDetailLoaded;
      emit(currentState.copyWith(isAcquirersLoading: true));
      try {
        final acquirers = await repository.fetchDeviceAssociatedAcquirers(deviceId);
        emit((state as DeviceDetailLoaded).copyWith(
          acquirersList: acquirers.cast(),
          isAcquirersLoading: false,
        ));
      } catch (_) {
        emit((state as DeviceDetailLoaded).copyWith(isAcquirersLoading: false));
      }
    }
  }

  Future<void> fetchHeartBeatReport(String serialNumber) async {
    if (state is DeviceDetailLoaded) {
      final currentState = state as DeviceDetailLoaded;
      emit(currentState.copyWith(isHeartBeatLoading: true));
      try {
        final heartbeats = await repository.fetchDeviceHeartBeatReport(serialNumber);
        emit((state as DeviceDetailLoaded).copyWith(
          heartBeatList: heartbeats.cast(),
          isHeartBeatLoading: false,
        ));
      } catch (_) {
        emit((state as DeviceDetailLoaded).copyWith(isHeartBeatLoading: false));
      }
    }
  }

  Future<void> changeTrafficFilter(String serialNumber, String sortBy) async {
    if (state is DeviceDetailLoaded) {
      final currentState = state as DeviceDetailLoaded;
      try {
        final traffic = await repository.fetchTrafficGraphReport(serialNumber, sortBy: sortBy);
        emit(currentState.copyWith(
          trafficGraph: traffic,
          trafficSortBy: sortBy,
        ));
      } catch (_) {}
    }
  }

  Future<void> changeSignalFilter(String serialNumber, String sortBy) async {
    if (state is DeviceDetailLoaded) {
      final currentState = state as DeviceDetailLoaded;
      try {
        final signal = await repository.fetchSignalStrengthReport(serialNumber, sortBy: sortBy);
        emit(currentState.copyWith(
          signalGraph: signal,
          signalSortBy: sortBy,
        ));
      } catch (_) {}
    }
  }
}
