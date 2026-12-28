import '../../data/models/device_audit_report_model.dart';
import '../../data/models/device_overview_model.dart';
import '../../data/models/device_transaction_model.dart';

abstract class IDeviceDetailRepository {
  Future<DeviceOverviewModel> fetchDeviceOverview(String serialNumber);

  Future<List<DeviceAuditItemModel>> fetchDeviceAuditReport(String deviceId);

  Future<Map<String, double>> fetchTrafficGraphReport(
    String serialNumber, {
    String sortBy = 'last_week',
  });

  Future<Map<String, double>> fetchActivityGraphReport(
    String serialNumber, {
    String sortBy = 'last_week',
  });

  Future<Map<String, double>> fetchSignalStrengthReport(
    String serialNumber, {
    String sortBy = 'last_week',
  });

  Future<List<dynamic>> fetchDeviceAssociatedAcquirers(String deviceId);

  Future<List<dynamic>> fetchDeviceHeartBeatReport(String serialNumber);

  Future<DeviceTransactionSearchResponseModel> fetchDeviceTransactions({
    required String deviceSerialNumber,
    required String tid,
    required DateTime startDate,
    required DateTime endDate,
    int page = 0,
    int size = 25,
  });
}
