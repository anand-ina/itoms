import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/network/api_client.dart';
import '../../../../core/utils/helpers.dart';
import '../../domain/repositories/i_home_repository.dart';
import '../models/user_details_model.dart';
import '../models/counts_model.dart';
import '../models/model_count_report_model.dart';
import '../models/report_chart_model.dart';

class HomeRepository implements IHomeRepository {
  final ApiClient apiClient;

  HomeRepository({required this.apiClient});

  @override
  Future<UserDetailsModel> fetchUserDetails() async {
    final payload = {
      "apiInContext": {
        "inputRefId": Helpers.generateRefId(),
        "timeStamp": Helpers.formatTimestamp(DateTime.now()),
      },
      "deviceMetaData": {
        "deviceId": "string",
      }
    };

    final response = await apiClient.post(
      ApiConstants.fetchUserDetailsUrl,
      data: payload,
    );

    final model = UserDetailsModel.fromJson(response.data as Map<String, dynamic>);
    
    // Dynamically persist fetched user info to SharedPreferences
    final prefs = await SharedPreferences.getInstance();
    if (model.name != null) await prefs.setString(AppConstants.keyUserName, model.name!);
    if (model.email != null) await prefs.setString(AppConstants.keyUserEmail, model.email!);
    if (model.preferredUsername != null) {
      await prefs.setString(AppConstants.keyPreferredUsername, model.preferredUsername!);
    }
    if (model.sub != null) {
      await prefs.setString(AppConstants.keyUserId, model.sub!);
    }

    return model;
  }

  @override
  Future<CountsModel> getAllCounts() async {
    final payload = {
      "apiInContext": {
        "inputRefId": Helpers.generateRefId(),
        "timeStamp": Helpers.formatTimestamp(DateTime.now()),
      }
    };

    final response = await apiClient.post(
      ApiConstants.getAllCountsUrl,
      data: payload,
    );

    return CountsModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<ModelCountReportModel> getModelsNameAndCountReport() async {
    final payload = {
      "apiInContext": {
        "inputRefId": Helpers.generateRefId(),
        "timeStamp": Helpers.formatTimestamp(DateTime.now()),
      }
    };

    final response = await apiClient.post(
      ApiConstants.getModelsNameAndCountReportUrl,
      data: payload,
    );

    return ModelCountReportModel.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<ReportChartData> getNewlyActivatedDevicesReport({String sortBy = 'last_week'}) async {
    final payload = {
      "apiInContext": {
        "inputRefId": Helpers.generateRefId(),
        "timeStamp": Helpers.formatTimestamp(DateTime.now()),
      },
      "reportInfo": {
        "sortBy": sortBy,
      }
    };

    final response = await apiClient.post(
      ApiConstants.getNewlyActivatedDevicesReportUrl,
      data: payload,
    );

    return ReportChartData.fromJson(response.data as Map<String, dynamic>);
  }

  @override
  Future<ReportChartData> getDeviceOnlineReport({String sortBy = 'last_week'}) async {
    final payload = {
      "apiInContext": {
        "inputRefId": Helpers.generateRefId(),
        "timeStamp": Helpers.formatTimestamp(DateTime.now()),
      },
      "reportInfo": {
        "sortBy": sortBy,
      }
    };

    final response = await apiClient.post(
      ApiConstants.getDeviceOnlineReportUrl,
      data: payload,
    );

    return ReportChartData.fromJson(response.data as Map<String, dynamic>);
  }
}
