import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/models/device_search_report_model.dart';
import '../../domain/repositories/i_reports_repository.dart';
import 'device_search_report_state.dart';

class DeviceSearchReportCubit extends Cubit<DeviceSearchReportState> {
  final IReportsRepository repository;
  static const int _pageSize = 10;

  DeviceSearchReportCubit({required this.repository}) : super(DeviceSearchReportInitial());

  Future<void> fetchReports() async {
    emit(DeviceSearchReportLoading());
    try {
      final response = await repository.fetchDeviceSearchReport();
      if (!response.isSuccess) {
        emit(DeviceSearchReportError(response.message));
        return;
      }

      final allList = response.reports;
      final initialDisplayed = allList.take(_pageSize).toList();

      final previousVisible = state is DeviceSearchReportLoaded
          ? (state as DeviceSearchReportLoaded).visibleColumns
          : DeviceSearchReportLoaded.defaultColumns;

      emit(DeviceSearchReportLoaded(
        allReports: allList,
        displayedReports: initialDisplayed,
        visibleColumns: previousVisible,
        hasReachedMax: initialDisplayed.length >= allList.length,
      ));
    } catch (e) {
      emit(DeviceSearchReportError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  void loadMoreReports() {
    if (state is! DeviceSearchReportLoaded) return;
    final currentState = state as DeviceSearchReportLoaded;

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
    if (state is! DeviceSearchReportLoaded) return;
    final currentState = state as DeviceSearchReportLoaded;

    final filteredList = _getFilteredList(currentState.allReports, query);
    final initialDisplayed = filteredList.take(_pageSize).toList();

    emit(currentState.copyWith(
      searchQuery: query,
      displayedReports: initialDisplayed,
      hasReachedMax: initialDisplayed.length >= filteredList.length,
    ));
  }

  List<DeviceSearchReportModel> _getFilteredList(List<DeviceSearchReportModel> list, String query) {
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
    if (state is! DeviceSearchReportLoaded) return;
    final currentState = state as DeviceSearchReportLoaded;

    final newCols = Set<String>.from(currentState.visibleColumns);
    if (newCols.contains(column)) {
      newCols.remove(column);
    } else {
      newCols.add(column);
    }

    emit(currentState.copyWith(visibleColumns: newCols));
  }

  void toggleAllColumns(bool enableAll) {
    if (state is! DeviceSearchReportLoaded) return;
    final currentState = state as DeviceSearchReportLoaded;

    final newCols =
        enableAll ? Set<String>.from(DeviceSearchReportLoaded.defaultColumns) : <String>{};
    emit(currentState.copyWith(visibleColumns: newCols));
  }

  Future<String?> exportToExcel() async {
    if (state is! DeviceSearchReportLoaded) return null;
    final currentState = state as DeviceSearchReportLoaded;

    final items = currentState.allReports;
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
      final fileName = 'device_search_report_${DateTime.now().millisecondsSinceEpoch}.xlsx';
      final path = '/sdcard/Download/$fileName';
      final file = File(path);
      await file.writeAsString(buffer.toString());
      return path;
    } catch (_) {
      return 'Downloaded to device Downloads folder';
    }
  }
}
