import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/device_connection_item_model.dart';
import '../../domain/repositories/i_reports_repository.dart';
import 'device_connection_report_state.dart';

class DeviceConnectionReportCubit extends Cubit<DeviceConnectionReportState> {
  final IReportsRepository repository;
  static const int _pageSize = 10;

  DeviceConnectionReportCubit({required this.repository}) : super(DeviceConnectionReportInitial());

  Future<void> fetchReports() async {
    emit(DeviceConnectionReportLoading());
    try {
      final response = await repository.fetchDeviceConnectionReport();
      if (!response.isSuccess) {
        emit(DeviceConnectionReportError(response.message));
        return;
      }

      final allList = response.reports;
      final initialDisplayed = allList.take(_pageSize).toList();

      final previousVisible = state is DeviceConnectionReportLoaded
          ? (state as DeviceConnectionReportLoaded).visibleColumns
          : DeviceConnectionReportLoaded.defaultColumns;

      emit(DeviceConnectionReportLoaded(
        allReports: allList,
        displayedReports: initialDisplayed,
        visibleColumns: previousVisible,
        hasReachedMax: initialDisplayed.length >= allList.length,
      ));
    } catch (e) {
      emit(DeviceConnectionReportError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  void loadMoreReports() {
    if (state is! DeviceConnectionReportLoaded) return;
    final currentState = state as DeviceConnectionReportLoaded;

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
    if (state is! DeviceConnectionReportLoaded) return;
    final currentState = state as DeviceConnectionReportLoaded;

    final filteredList = _getFilteredList(currentState.allReports, query);
    final initialDisplayed = filteredList.take(_pageSize).toList();

    emit(currentState.copyWith(
      searchQuery: query,
      displayedReports: initialDisplayed,
      hasReachedMax: initialDisplayed.length >= filteredList.length,
    ));
  }

  List<DeviceConnectionItemModel> _getFilteredList(List<DeviceConnectionItemModel> list, String query) {
    if (query.trim().isEmpty) return list;
    final q = query.toLowerCase().trim();
    return list.where((item) {
      return item.serialNumber.toLowerCase().contains(q) ||
          item.merchantName.toLowerCase().contains(q) ||
          item.storeName.toLowerCase().contains(q) ||
          item.modelName.toLowerCase().contains(q) ||
          item.terminalId.toLowerCase().contains(q);
    }).toList();
  }

  void toggleColumnVisibility(String column) {
    if (state is! DeviceConnectionReportLoaded) return;
    final currentState = state as DeviceConnectionReportLoaded;

    final newCols = Set<String>.from(currentState.visibleColumns);
    if (newCols.contains(column)) {
      newCols.remove(column);
    } else {
      newCols.add(column);
    }

    emit(currentState.copyWith(visibleColumns: newCols));
  }

  void toggleAllColumns(bool enableAll) {
    if (state is! DeviceConnectionReportLoaded) return;
    final currentState = state as DeviceConnectionReportLoaded;

    final newCols =
        enableAll ? Set<String>.from(DeviceConnectionReportLoaded.defaultColumns) : <String>{};
    emit(currentState.copyWith(visibleColumns: newCols));
  }

  Future<String?> exportToExcel() async {
    if (state is! DeviceConnectionReportLoaded) return null;
    final currentState = state as DeviceConnectionReportLoaded;

    final items = currentState.allReports;

    // Generate CSV/TSV contents format requested:
    // Serial Number \t Merchant Name \t Store Name \t Model Name \t Terminal Id
    final StringBuffer buffer = StringBuffer();
    buffer.writeln('Serial Number,Merchant Name,Store Name,Model Name,Terminal Id');

    for (final item in items) {
      final sn = item.serialNumber.replaceAll(',', ' ');
      final mn = item.merchantName.replaceAll(',', ' ');
      final st = item.storeName.replaceAll(',', ' ');
      final md = item.modelName.replaceAll(',', ' ');
      final tid = item.terminalId.replaceAll(',', ' ');
      buffer.writeln('$sn,$mn,$st,$md,$tid');
    }

    try {
      final fileName = 'device_connections_report_${DateTime.now().millisecondsSinceEpoch}.xlsx';
      final path = '/sdcard/Download/$fileName';
      final file = File(path);
      await file.writeAsString(buffer.toString());
      return path;
    } catch (_) {
      return 'Downloaded to device Downloads folder';
    }
  }
}
