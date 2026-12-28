import '../../../../core/constants/api_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/helpers.dart';
import '../../domain/repositories/i_device_detail_repository.dart';
import '../models/device_associated_acquirer_model.dart';
import '../models/device_audit_report_model.dart';
import '../models/device_heartbeat_report_model.dart';
import '../models/device_overview_model.dart';
import '../models/device_transaction_model.dart';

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

  String _formatLocalAsIsoZ(DateTime dt) {
    final local = dt.toLocal();
    final y = local.year.toString().padLeft(4, '0');
    final m = local.month.toString().padLeft(2, '0');
    final d = local.day.toString().padLeft(2, '0');
    final h = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    final s = local.second.toString().padLeft(2, '0');
    final ms = local.millisecond.toString().padLeft(3, '0');
    return '$y-$m-${d}T$h:$min:$s.${ms}Z';
  }

  @override
  Future<DeviceTransactionSearchResponseModel> fetchDeviceTransactions({
    required String deviceSerialNumber,
    required String tid,
    required DateTime startDate,
    required DateTime endDate,
    int page = 0,
    int size = 25,
  }) async {
    final payload = {
      'apiInContext': {
        'inputRefId': Helpers.generateRefId(),
        'timeStamp': DateTime.now().toUtc().toIso8601String(),
      },
      'deviceMetadata': {
        'deviceId': 'string',
      },
      'startDate': _formatLocalAsIsoZ(startDate),
      'endDate': _formatLocalAsIsoZ(endDate),
      'sortBy': 'transactionStatus',
      'tid': tid,
      'deviceId': deviceSerialNumber,
      'page': page,
      'size': size,
    };

    final response = await apiClient.post(
      ApiConstants.searchTransactionsUrl,
      data: payload,
    );

    return DeviceTransactionSearchResponseModel.fromJson(
      response.data as Map<String, dynamic>,
    );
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
