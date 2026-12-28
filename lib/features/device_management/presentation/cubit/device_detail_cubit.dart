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

  void changeTab(
    int index, {
    required String deviceId,
    required String serialNumber,
    String tid = '',
  }) {
    if (state is DeviceDetailLoaded) {
      final currentState = state as DeviceDetailLoaded;
      emit(currentState.copyWith(selectedTab: index));

      // Fetch Acquirers if Tab 1 (Acquirer) selected
      if (index == 1 && currentState.acquirersList.isEmpty) {
        fetchAcquirers(deviceId);
      }
      // Fetch Transactions if Tab 2 (Transactions) selected
      if (index == 2 &&
          !currentState.hasLoadedTransactions &&
          !currentState.isTransactionsLoading) {
        fetchTransactions(serialNumber: serialNumber, tid: tid);
      }
      // Fetch HeartBeat reports if Tab 3 (HeartBeat) or Tab 4 (Installed Apps) selected
      if ((index == 3 || index == 4) && currentState.heartBeatList.isEmpty) {
        fetchHeartBeatReport(serialNumber);
      }
    }
  }

  DateTime _startDateForRange(DateTime endDate, String range) {
    switch (range) {
      case '1h':
        return endDate.subtract(const Duration(hours: 1));
      case '7d':
        return endDate.subtract(const Duration(days: 7));
      case '30d':
        return endDate.subtract(const Duration(days: 30));
      case '24h':
      default:
        return endDate.subtract(const Duration(hours: 24));
    }
  }

  Future<void> fetchTransactions({
    required String serialNumber,
    required String tid,
    String? range,
    bool loadMore = false,
  }) async {
    if (state is! DeviceDetailLoaded) return;
    final currentState = state as DeviceDetailLoaded;
    final activeRange = range ?? currentState.transactionsRange;
    final nextPage = loadMore ? currentState.transactionsPage + 1 : 0;

    if (loadMore) {
      if (currentState.isTransactionsLoadingMore ||
          currentState.transactionsList.length >=
              currentState.transactionsTotalCount) {
        return;
      }
      emit(currentState.copyWith(isTransactionsLoadingMore: true));
    } else {
      emit(
        currentState.copyWith(
          isTransactionsLoading: true,
          transactionsRange: activeRange,
          clearTransactionsError: true,
        ),
      );
    }

    try {
      final endDate = DateTime.now();
      final startDate = _startDateForRange(endDate, activeRange);
      final res = await repository.fetchDeviceTransactions(
        deviceSerialNumber: serialNumber,
        tid: tid,
        startDate: startDate,
        endDate: endDate,
        page: nextPage,
        size: 25,
      );

      if (state is! DeviceDetailLoaded) return;
      final latestState = state as DeviceDetailLoaded;
      final updatedList = loadMore
          ? [...latestState.transactionsList, ...res.transactions]
          : res.transactions;

      emit(
        latestState.copyWith(
          transactionsList: updatedList,
          transactionsTotalCount: res.totalCount,
          transactionsPage: nextPage,
          transactionsRange: activeRange,
          hasLoadedTransactions: true,
          isTransactionsLoading: false,
          isTransactionsLoadingMore: false,
          clearTransactionsError: true,
        ),
      );
    } catch (e) {
      if (state is! DeviceDetailLoaded) return;
      final latestState = state as DeviceDetailLoaded;
      emit(
        latestState.copyWith(
          hasLoadedTransactions: true,
          isTransactionsLoading: false,
          isTransactionsLoadingMore: false,
          transactionsError: e
              .toString()
              .replaceAll('AppException:', '')
              .replaceAll('Exception:', '')
              .trim(),
        ),
      );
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
