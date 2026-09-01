import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/helpers.dart';
import '../../domain/repositories/i_device_detail_repository.dart';
import '../models/device_associated_acquirer_model.dart';
import '../models/device_audit_report_model.dart';
import '../models/device_heartbeat_report_model.dart';
import '../models/device_overview_model.dart';

class DeviceDetailRepository implements IDeviceDetailRepository {
  final ApiClient apiClient;

  DeviceDetailRepository({required this.apiClient});

  @override
  Future<DeviceOverviewModel> fetchDeviceOverview(String serialNumber) async {
    final payload = {
      "apiInContext": {
        "inputRefId": Helpers.generateRefId(),
        "timeStamp": Helpers.formatTimestamp(DateTime.now()),
      },
      "reportInfo": {
        "validFrom": "2026-08-24-00-00",
        "validUpTo": "2026-09-01-00-00",
        "serialNumber": serialNumber,
      }
    };

    final response = await apiClient.post(
      ApiConstants.getDeviceOverviewBySerialNumberUrl,
      data: payload,
    );

    return DeviceOverviewModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<List<DeviceAuditItemModel>> fetchDeviceAuditReport(String deviceId) async {
    final payload = {
      "apiInContext": {
        "inputRefId": Helpers.generateRefId(),
        "timeStamp": Helpers.formatTimestamp(DateTime.now()),
      },
      "gtmsCommonRequest": {
        "id": deviceId,
      }
    };

    final response = await apiClient.post(
      ApiConstants.getDeviceAssociateAuditReportUrl,
      data: payload,
    );

    final data = (response.data as Map<String, dynamic>)['outputData'];
    return DeviceAuditItemModel.fromJsonList(data);
  }

  @override
  Future<List<DeviceAssociatedAcquirerModel>> fetchDeviceAssociatedAcquirers(String deviceId) async {
    final payload = {
      "apiInContext": {
        "inputRefId": Helpers.generateRefId(),
        "timeStamp": Helpers.formatTimestamp(DateTime.now()),
      },
      "gtmsCommonRequest": {
        "id": deviceId,
      }
    };

    final response = await apiClient.post(
      ApiConstants.getDeviceAssociatedAcquirersUrl,
      data: payload,
    );

    final data = (response.data as Map<String, dynamic>)['outputData'];
    return DeviceAssociatedAcquirerModel.fromJsonList(data);
  }

  @override
  Future<List<DeviceHeartBeatReportModel>> fetchDeviceHeartBeatReport(String serialNumber) async {
    final payload = {
      "apiInContext": {
        "inputRefId": Helpers.generateRefId(),
        "timeStamp": Helpers.formatTimestamp(DateTime.now()),
      },
      "serialNumber": serialNumber,
    };

    final response = await apiClient.post(
      ApiConstants.getDeviceHeartBeatReportBySerialNumberUrl,
      data: payload,
    );

    final data = (response.data as Map<String, dynamic>)['outputData'];
    return DeviceHeartBeatReportModel.fromJsonList(data);
  }

  @override
  Future<Map<String, double>> fetchTrafficGraphReport(
    String serialNumber, {
    String sortBy = 'last_week',
  }) async {
    final payload = {
      "apiInContext": {
        "inputRefId": Helpers.generateRefId(),
        "timeStamp": Helpers.formatTimestamp(DateTime.now()),
      },
      "reportInfo": {
        "serialNumber": serialNumber,
        "sortBy": sortBy,
      }
    };

    final response = await apiClient.post(
      ApiConstants.getTrafficGraphReportUrl,
      data: payload,
    );

    return _parseGraphData((response.data as Map<String, dynamic>)['outputData']);
  }

  @override
  Future<Map<String, double>> fetchActivityGraphReport(
    String serialNumber, {
    String sortBy = 'last_week',
  }) async {
    final payload = {
      "apiInContext": {
        "inputRefId": Helpers.generateRefId(),
        "timeStamp": Helpers.formatTimestamp(DateTime.now()),
      },
      "reportInfo": {
        "serialNumber": serialNumber,
        "sortBy": sortBy,
      }
    };

    final response = await apiClient.post(
      ApiConstants.getActivityGraphReportUrl,
      data: payload,
    );

    return _parseGraphData((response.data as Map<String, dynamic>)['outputData']);
  }

  @override
  Future<Map<String, double>> fetchSignalStrengthReport(
    String serialNumber, {
    String sortBy = 'last_week',
  }) async {
    final payload = {
      "apiInContext": {
        "inputRefId": Helpers.generateRefId(),
        "timeStamp": Helpers.formatTimestamp(DateTime.now()),
      },
      "reportInfo": {
        "serialNumber": serialNumber,
        "sortBy": sortBy,
      }
    };

    final response = await apiClient.post(
      ApiConstants.getSignalStrengthReportUrl,
      data: payload,
    );

    return _parseGraphData((response.data as Map<String, dynamic>)['outputData']);
  }

  Map<String, double> _parseGraphData(dynamic data) {
    if (data is Map) {
      return data.map((key, value) => MapEntry(
            key.toString(),
            (value as num?)?.toDouble() ?? 0.0,
          ));
    }
    return {};
  }
}
