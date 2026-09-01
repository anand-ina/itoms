import '../../data/models/device_audit_report_model.dart';
import '../../data/models/device_overview_model.dart';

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
}
