import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/device_swap_report_model.dart';
import '../../domain/repositories/i_reports_repository.dart';
import 'swap_device_status_state.dart';

class SwapDeviceStatusCubit extends Cubit<SwapDeviceStatusState> {
  final IReportsRepository repository;
  static const int _pageSize = 10;

  SwapDeviceStatusCubit({required this.repository}) : super(SwapDeviceStatusInitial());

  Future<void> fetchReports() async {
    emit(SwapDeviceStatusLoading());
    try {
      final response = await repository.fetchDeviceSwapReport();
      if (!response.isSuccess) {
        emit(SwapDeviceStatusError(response.message));
        return;
      }

      final allList = response.reports;
      final initialDisplayed = allList.take(_pageSize).toList();

      final previousVisible = state is SwapDeviceStatusLoaded
          ? (state as SwapDeviceStatusLoaded).visibleColumns
          : SwapDeviceStatusLoaded.defaultColumns;

      emit(SwapDeviceStatusLoaded(
        allReports: allList,
        displayedReports: initialDisplayed,
        visibleColumns: previousVisible,
        hasReachedMax: initialDisplayed.length >= allList.length,
      ));
    } catch (e) {
      emit(SwapDeviceStatusError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  void loadMoreReports() {
    if (state is! SwapDeviceStatusLoaded) return;
    final currentState = state as SwapDeviceStatusLoaded;

    if (currentState.hasReachedMax || currentState.isLoadingMore) return;

    final filteredList = _getFilteredList(currentState.allReports, currentState.searchQuery);
    final currentCount = currentState.displayedReports.length;

    if (currentCount >= filteredList.length) {
      emit(currentState.copyWith(hasReachedMax: true));
      return;
    }

    emit(currentState.copyWith(isLoadingMore: true));

    Future.delayed(const Duration(milliseconds: 300), () {
      final nextBatchCount = currentCount + _pageSize;
      final nextDisplayed = filteredList.take(nextBatchCount).toList();

      emit(currentState.copyWith(
        displayedReports: nextDisplayed,
        isLoadingMore: false,
        hasReachedMax: nextDisplayed.length >= filteredList.length,
      ));
    });
  }

  void searchReports(String query) {
    if (state is! SwapDeviceStatusLoaded) return;
    final currentState = state as SwapDeviceStatusLoaded;

    final filteredList = _getFilteredList(currentState.allReports, query);
    final initialDisplayed = filteredList.take(_pageSize).toList();

    emit(currentState.copyWith(
      searchQuery: query,
      displayedReports: initialDisplayed,
      hasReachedMax: initialDisplayed.length >= filteredList.length,
    ));
  }

  List<DeviceSwapReportModel> _getFilteredList(
      List<DeviceSwapReportModel> list, String query) {
    if (query.trim().isEmpty) return list;
    final q = query.toLowerCase().trim();
    return list.where((item) {
      return item.currentDeviceSerialNumber.toLowerCase().contains(q) ||
          item.swappedOutDeviceSerialNumber.toLowerCase().contains(q) ||
          item.currentDeviceTerminalId.toLowerCase().contains(q) ||
          item.swappedOutDeviceTerminalId.toLowerCase().contains(q);
    }).toList();
  }

  void toggleColumnVisibility(String column) {
    if (state is! SwapDeviceStatusLoaded) return;
    final currentState = state as SwapDeviceStatusLoaded;

    final newCols = Set<String>.from(currentState.visibleColumns);
    if (newCols.contains(column)) {
      newCols.remove(column);
    } else {
      newCols.add(column);
    }

    emit(currentState.copyWith(visibleColumns: newCols));
  }

  void toggleAllColumns(bool enableAll) {
    if (state is! SwapDeviceStatusLoaded) return;
    final currentState = state as SwapDeviceStatusLoaded;

    final newCols =
        enableAll ? Set<String>.from(SwapDeviceStatusLoaded.defaultColumns) : <String>{};
    emit(currentState.copyWith(visibleColumns: newCols));
  }

  Future<String?> exportToExcel() async {
    if (state is! SwapDeviceStatusLoaded) return null;
    final currentState = state as SwapDeviceStatusLoaded;

    final items = currentState.allReports;
    final StringBuffer buffer = StringBuffer();
    buffer.writeln('Current Serial Number,Swapped Out Serial Number,Current Terminal Id,Swapped Out Terminal Id,Swapped On');

    for (final item in items) {
      final csn = item.currentDeviceSerialNumber.replaceAll(',', ' ');
      final ssn = item.swappedOutDeviceSerialNumber.replaceAll(',', ' ');
      final ctid = item.currentDeviceTerminalId.replaceAll(',', ' ');
      final stid = item.swappedOutDeviceTerminalId.replaceAll(',', ' ');
      final son = item.formattedSwappedOnDate.replaceAll(',', ' ');
      buffer.writeln('$csn,$ssn,$ctid,$stid,$son');
    }

    try {
      final fileName = 'swap_device_report_${DateTime.now().millisecondsSinceEpoch}.xlsx';
      final path = '/sdcard/Download/$fileName';
      final file = File(path);
      await file.writeAsString(buffer.toString());
      return path;
    } catch (_) {
      return 'Downloaded to device Downloads folder';
    }
  }
}
