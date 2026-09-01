import '../../../device_management/data/models/devices_response_model.dart';
import '../../data/models/device_connection_report_response_model.dart';
import '../../data/models/device_parameter_status_report_model.dart';
import '../../data/models/device_search_report_model.dart';
import '../../data/models/device_swap_report_model.dart';

import '../../data/models/device_audit_report_item_model.dart';
import '../../data/models/rki_key_action_status_model.dart';

abstract class IReportsRepository {
  Future<DeviceConnectionReportResponseModel> fetchDeviceConnectionReport();
  Future<DevicesResponseModel> fetchDeviceHeartBeatHistory();
  Future<DeviceSearchReportResponseModel> fetchDeviceSearchReport();
  Future<DeviceParameterStatusReportResponseModel> fetchDeviceParameterStatusReport();
  Future<DeviceSwapReportResponseModel> fetchDeviceSwapReport();
  Future<DeviceAuditReportResponseModel> fetchDeviceAssociateAuditReport(String deviceId);
  Future<RkiKeyActionStatusResponseModel> fetchRkiKeysActionStatus();
}
