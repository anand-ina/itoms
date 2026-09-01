import '../../data/models/user_details_model.dart';
import '../../data/models/counts_model.dart';
import '../../data/models/model_count_report_model.dart';
import '../../data/models/report_chart_model.dart';

abstract class IHomeRepository {
  Future<UserDetailsModel> fetchUserDetails();
  Future<CountsModel> getAllCounts();
  Future<ModelCountReportModel> getModelsNameAndCountReport();
  Future<ReportChartData> getNewlyActivatedDevicesReport({String sortBy = 'last_week'});
  Future<ReportChartData> getDeviceOnlineReport({String sortBy = 'last_week'});
}
