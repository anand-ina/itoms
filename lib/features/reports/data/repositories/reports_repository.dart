import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../../device_management/data/models/devices_response_model.dart';
import '../../domain/repositories/i_reports_repository.dart';
import '../models/device_audit_report_item_model.dart';
import '../models/device_connection_report_response_model.dart';
import '../models/device_parameter_status_report_model.dart';
import '../models/device_search_report_model.dart';
import '../models/device_swap_report_model.dart';
import '../models/rki_key_action_status_model.dart';

class ReportsRepository implements IReportsRepository {
  final ApiClient _apiClient;

  ReportsRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Map<String, dynamic> get _contextPayload => {
        'apiInContext': {
          'inputRefId': 'REF-${DateTime.now().millisecondsSinceEpoch}',
          'timeStamp': DateTime.now().toUtc().toIso8601String(),
        },
      };

  @override
  Future<DeviceConnectionReportResponseModel> fetchDeviceConnectionReport() async {
    try {
      final response = await _apiClient.post(
        ApiConstants.getDeviceConnectionsReportUrl,
        data: _contextPayload,
      );

      if (response.statusCode == 200 && response.data != null) {
        return DeviceConnectionReportResponseModel.fromJson(response.data as Map<String, dynamic>);
      }
      return DeviceConnectionReportResponseModel(
        code: '500',
        message: 'Failed to fetch device connection report',
        reports: [],
      );
    } catch (e) {
      if (e is AppException) {
        return DeviceConnectionReportResponseModel(
          code: (e.statusCode ?? 500).toString(),
          message: e.message,
          reports: [],
        );
      }
      return DeviceConnectionReportResponseModel(
        code: '500',
        message: e.toString().replaceAll('Exception: ', ''),
        reports: [],
      );
    }
  }

  @override
  Future<DevicesResponseModel> fetchDeviceHeartBeatHistory() async {
    try {
      final response = await _apiClient.post(
        ApiConstants.getAllDevicesUrl,
        data: _contextPayload,
      );

      if (response.statusCode == 200 && response.data != null) {
        return DevicesResponseModel.fromJson(response.data as Map<String, dynamic>);
      }
      return DevicesResponseModel(
        code: '500',
        message: 'Failed to fetch heart beat history',
        devices: [],
      );
    } catch (e) {
      if (e is AppException) {
        return DevicesResponseModel(
          code: (e.statusCode ?? 500).toString(),
          message: e.message,
          devices: [],
        );
      }
      return DevicesResponseModel(
        code: '500',
        message: e.toString().replaceAll('Exception: ', ''),
        devices: [],
      );
    }
  }

  @override
  Future<DeviceSearchReportResponseModel> fetchDeviceSearchReport() async {
    try {
      final response = await _apiClient.post(
        ApiConstants.getDeviceSearchReportUrl,
        data: _contextPayload,
      );

      if (response.statusCode == 200 && response.data != null) {
        return DeviceSearchReportResponseModel.fromJson(response.data as Map<String, dynamic>);
      }
      return DeviceSearchReportResponseModel(
        code: '500',
        message: 'Failed to fetch device search report',
        reports: [],
      );
    } catch (e) {
      if (e is AppException) {
        return DeviceSearchReportResponseModel(
          code: (e.statusCode ?? 500).toString(),
          message: e.message,
          reports: [],
        );
      }
      return DeviceSearchReportResponseModel(
        code: '500',
        message: e.toString().replaceAll('Exception: ', ''),
        reports: [],
      );
    }
  }

  @override
  Future<DeviceParameterStatusReportResponseModel> fetchDeviceParameterStatusReport() async {
    try {
      final response = await _apiClient.post(
        ApiConstants.getDeviceParameterStatusReportUrl,
        data: _contextPayload,
      );

      if (response.statusCode == 200 && response.data != null) {
        return DeviceParameterStatusReportResponseModel.fromJson(response.data as Map<String, dynamic>);
      }
      return DeviceParameterStatusReportResponseModel(
        code: '500',
        message: 'Failed to fetch parameter status report',
        reports: [],
      );
    } catch (e) {
      if (e is AppException) {
        return DeviceParameterStatusReportResponseModel(
          code: (e.statusCode ?? 500).toString(),
          message: e.message,
          reports: [],
        );
      }
      return DeviceParameterStatusReportResponseModel(
        code: '500',
        message: e.toString().replaceAll('Exception: ', ''),
        reports: [],
      );
    }
  }

  @override
  Future<DeviceSwapReportResponseModel> fetchDeviceSwapReport() async {
    try {
      final response = await _apiClient.post(
        ApiConstants.getDeviceSwapReportUrl,
        data: _contextPayload,
      );

      if (response.statusCode == 200 && response.data != null) {
        return DeviceSwapReportResponseModel.fromJson(response.data as Map<String, dynamic>);
      }
      return DeviceSwapReportResponseModel(
        code: '500',
        message: 'Failed to fetch swap device report',
        reports: [],
      );
    } catch (e) {
      if (e is AppException) {
        return DeviceSwapReportResponseModel(
          code: (e.statusCode ?? 500).toString(),
          message: e.message,
          reports: [],
        );
      }
      return DeviceSwapReportResponseModel(
        code: '500',
        message: e.toString().replaceAll('Exception: ', ''),
        reports: [],
      );
    }
  }

  @override
  Future<DeviceAuditReportResponseModel> fetchDeviceAssociateAuditReport(String deviceId) async {
    try {
      final payload = {
        'apiInContext': {
          'inputRefId': 'REF-${DateTime.now().millisecondsSinceEpoch}',
          'timeStamp': DateTime.now().toUtc().toIso8601String(),
        },
        'gtmsCommonRequest': {
          'id': deviceId,
        },
      };

      final response = await _apiClient.post(
        ApiConstants.getDeviceAssociateAuditReportUrl,
        data: payload,
      );

      if (response.statusCode == 200 && response.data != null) {
        return DeviceAuditReportResponseModel.fromJson(response.data as Map<String, dynamic>);
      }
      return DeviceAuditReportResponseModel(
        code: '500',
        message: 'Failed to fetch device audit report',
        logs: [],
      );
    } catch (e) {
      if (e is AppException) {
        return DeviceAuditReportResponseModel(
          code: (e.statusCode ?? 500).toString(),
          message: e.message,
          logs: [],
        );
      }
      return DeviceAuditReportResponseModel(
        code: '500',
        message: e.toString().replaceAll('Exception: ', ''),
        logs: [],
      );
    }
  }

  @override
  Future<RkiKeyActionStatusResponseModel> fetchRkiKeysActionStatus() async {
    try {
      final response = await _apiClient.post(
        ApiConstants.getAllRkiKeysActionStatusUrl,
        data: _contextPayload,
      );

      if (response.statusCode == 200 && response.data != null) {
        return RkiKeyActionStatusResponseModel.fromJson(response.data as Map<String, dynamic>);
      }
      return RkiKeyActionStatusResponseModel(
        code: '500',
        message: 'Failed to fetch RKI keys action status',
        items: [],
      );
    } catch (e) {
      if (e is AppException) {
        return RkiKeyActionStatusResponseModel(
          code: (e.statusCode ?? 500).toString(),
          message: e.message,
          items: [],
        );
      }
      return RkiKeyActionStatusResponseModel(
        code: '500',
        message: e.toString().replaceAll('Exception: ', ''),
        items: [],
      );
    }
  }
}
