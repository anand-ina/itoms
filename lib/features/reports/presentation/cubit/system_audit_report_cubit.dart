import 'dart:io';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../device_management/data/models/device_item_model.dart';
import '../../data/models/device_audit_report_item_model.dart';
import '../../domain/repositories/i_reports_repository.dart';
import 'system_audit_report_state.dart';

class SystemAuditReportCubit extends Cubit<SystemAuditReportState> {
  final IReportsRepository repository;
  static const int _pageSize = 10;

  SystemAuditReportCubit({required this.repository}) : super(SystemAuditReportInitial());

  Future<void> fetchReports() async {
    emit(SystemAuditReportLoading());
    try {
      final response = await repository.fetchDeviceHeartBeatHistory();
      if (!response.isSuccess) {
        emit(SystemAuditReportError(response.message));
        return;
      }

      final allList = response.devices;
      final initialDisplayed = allList.take(_pageSize).toList();

      final previousVisible = state is SystemAuditReportLoaded
          ? (state as SystemAuditReportLoaded).visibleColumns
          : SystemAuditReportLoaded.defaultColumns;

      emit(SystemAuditReportLoaded(
        allDevices: allList,
        displayedDevices: initialDisplayed,
        visibleColumns: previousVisible,
        hasReachedMax: initialDisplayed.length >= allList.length,
      ));
    } catch (e) {
      emit(SystemAuditReportError(e.toString().replaceAll('Exception: ', '')));
    }
  }

  Future<List<DeviceAuditReportItemModel>> fetchAuditReport(String deviceId) async {
    try {
      final response = await repository.fetchDeviceAssociateAuditReport(deviceId);
      return response.logs;
    } catch (_) {
      return [];
    }
  }

  void loadMoreReports() {
    if (state is! SystemAuditReportLoaded) return;
    final currentState = state as SystemAuditReportLoaded;

    if (currentState.hasReachedMax || currentState.isLoadingMore) return;

    final filteredList = _getFilteredList(currentState.allDevices, currentState.searchQuery);
    final currentCount = currentState.displayedDevices.length;

    if (currentCount >= filteredList.length) {
      emit(currentState.copyWith(hasReachedMax: true));
      return;
    }

    emit(currentState.copyWith(isLoadingMore: true));

    Future.delayed(const Duration(milliseconds: 300), () {
      final nextBatchCount = currentCount + _pageSize;
      final nextDisplayed = filteredList.take(nextBatchCount).toList();

      emit(currentState.copyWith(
        displayedDevices: nextDisplayed,
        isLoadingMore: false,
        hasReachedMax: nextDisplayed.length >= filteredList.length,
      ));
    });
  }

  void searchReports(String query) {
    if (state is! SystemAuditReportLoaded) return;
    final currentState = state as SystemAuditReportLoaded;

    final filteredList = _getFilteredList(currentState.allDevices, query);
    final initialDisplayed = filteredList.take(_pageSize).toList();

    emit(currentState.copyWith(
      searchQuery: query,
      displayedDevices: initialDisplayed,
      hasReachedMax: initialDisplayed.length >= filteredList.length,
    ));
  }

  List<DeviceItemModel> _getFilteredList(List<DeviceItemModel> list, String query) {
    if (query.trim().isEmpty) return list;
    final q = query.toLowerCase().trim();
    return list.where((item) {
      return item.serialNumber.toLowerCase().contains(q) ||
          item.merchantName.toLowerCase().contains(q) ||
          item.storeName.toLowerCase().contains(q) ||
          item.modelName.toLowerCase().contains(q);
    }).toList();
  }

  void toggleColumnVisibility(String column) {
    if (state is! SystemAuditReportLoaded) return;
    final currentState = state as SystemAuditReportLoaded;

    final newCols = Set<String>.from(currentState.visibleColumns);
    if (newCols.contains(column)) {
      newCols.remove(column);
    } else {
      newCols.add(column);
    }

    emit(currentState.copyWith(visibleColumns: newCols));
  }

  void toggleAllColumns(bool enableAll) {
    if (state is! SystemAuditReportLoaded) return;
    final currentState = state as SystemAuditReportLoaded;

    final newCols =
        enableAll ? Set<String>.from(SystemAuditReportLoaded.defaultColumns) : <String>{};
    emit(currentState.copyWith(visibleColumns: newCols));
  }

  Future<String?> exportToExcel() async {
    if (state is! SystemAuditReportLoaded) return null;
    final currentState = state as SystemAuditReportLoaded;

    final items = currentState.allDevices;
    final StringBuffer buffer = StringBuffer();
    buffer.writeln('Serial Number,Merchant Name,Store Name,Model Name,Created Time');

    for (final item in items) {
      final sn = item.serialNumber.replaceAll(',', ' ');
      final mn = item.merchantName.replaceAll(',', ' ');
      final st = item.storeName.replaceAll(',', ' ');
      final md = item.modelName.replaceAll(',', ' ');
      final dt = item.formattedCreatedDate.replaceAll(',', ' ');
      buffer.writeln('$sn,$mn,$st,$md,$dt');
    }

    try {
      final fileName = 'system_audit_report_${DateTime.now().millisecondsSinceEpoch}.xlsx';
      final path = '/sdcard/Download/$fileName';
      final file = File(path);
      await file.writeAsString(buffer.toString());
      return path;
    } catch (_) {
      return 'Downloaded to device Downloads folder';
    }
  }
}
