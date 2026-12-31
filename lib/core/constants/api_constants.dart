class ApiConstants {
  // Base URLs
  static const String keyAuthBaseUrl = 'https://ina.pos.demo-keyauth.ngrok.dev';
  static const String demoGtmsBaseUrl = 'https://ina.pos.demo-gtms.ngrok.dev';
  static const String txnBaseUrl = 'https://ina.pos.demo-txn.ngrok.dev';

  // Transactions Endpoints
  static const String searchTransactionsUrl = '$txnBaseUrl/txn/api/v1/search';

  // Auth & User Endpoints
  static const String loginUrl = '$keyAuthBaseUrl/api/user/web/login';
  static const String logoutUrl = '$keyAuthBaseUrl/api/user/logout';
  static const String fetchUserDetailsUrl =
      '$keyAuthBaseUrl/api/admin/fetchUserDetails';
  static const String fetchAllUserDetailsUrl =
      '$keyAuthBaseUrl/api/admin/fetchAllUserDetails';
  static const String createUserUrl = '$keyAuthBaseUrl/api/admin/create';
  static const String fetchClientRolesUrl =
      '$keyAuthBaseUrl/api/admin/fetchClientRoles';
  static const String createClientRoleUrl =
      '$keyAuthBaseUrl/api/admin/createClientRole';
  static const String userRolesUrl = '$keyAuthBaseUrl/api/admin/userRoles';
  static const String unassignUrl = '$keyAuthBaseUrl/api/admin/unassign';
  static const String assignClientRoleToUserUrl =
      '$keyAuthBaseUrl/api/admin/assignClientRoleToUser';
  static const String updatePasswordUrl =
      '$keyAuthBaseUrl/api/admin/updatePassword';

  // Dashboard & Device Reports Endpoints
  static const String getAllCountsUrl =
      '$demoGtmsBaseUrl/api/ina/tms/device/getAllCounts';
  static const String getModelsNameAndCountReportUrl =
      '$demoGtmsBaseUrl/api/ina/tms/reports/getModelsNameAndCountReport';
  static const String getNewlyActivatedDevicesReportUrl =
      '$demoGtmsBaseUrl/api/ina/tms/reports/getNewlyActivatedDevicesReport';
  static const String getDeviceOnlineReportUrl =
      '$demoGtmsBaseUrl/api/ina/tms/reports/getDeviceOnlineReport';

  // Acquirers Endpoints
  static const String getAllAcquirersUrl =
      '$demoGtmsBaseUrl/api/ina/tms/acquirerTxn/getAll';
  static const String addAcquirerUrl =
      '$demoGtmsBaseUrl/api/ina/tms/acquirerTxn/add';
  static const String updateAcquirerUrl =
      '$demoGtmsBaseUrl/api/ina/tms/acquirerTxn/update';
  static const String deleteAcquirerUrl =
      '$demoGtmsBaseUrl/api/ina/tms/acquirerTxn/delete';

  // Device Management Endpoints
  static const String getAllDevicesUrl =
      '$demoGtmsBaseUrl/api/ina/tms/device/getAll';
  static const String addDeviceUrl = '$demoGtmsBaseUrl/api/ina/tms/device/add';
  static const String updateDeviceUrl =
      '$demoGtmsBaseUrl/api/ina/tms/device/update';
  static const String deleteDeviceUrl =
      '$demoGtmsBaseUrl/api/ina/tms/device/delete';
  static const String deleteDevicesToReduceMaxDeviceCountUrl =
      '$demoGtmsBaseUrl/api/ina/tms/makerChecker/maxDeviceCountRequest/deleteDevicesToReduceMaxDeviceCount';
  static const String bulkBlockOrUnBlockUrl =
      '$demoGtmsBaseUrl/api/ina/tms/device/bulkBlockOrUnBlock';
  static const String swapDeviceUrl =
      '$demoGtmsBaseUrl/api/ina/tms/device/swap';
  static const String getAllStoresUrl =
      '$demoGtmsBaseUrl/api/ina/tms/store/getAll';
  static const String getAllModelsUrl =
      '$demoGtmsBaseUrl/api/ina/tms/model/getAll';
  static const String addModelUrl = '$demoGtmsBaseUrl/api/ina/tms/model/add';
  static const String updateModelUrl =
      '$demoGtmsBaseUrl/api/ina/tms/model/update';
  static const String deleteModelUrl =
      '$demoGtmsBaseUrl/api/ina/tms/model/delete';
  static const String getAllMerchantsUrl =
      '$demoGtmsBaseUrl/api/ina/tms/merchant/getAll';
  static const String getMerchantByIdUrl =
      '$demoGtmsBaseUrl/api/ina/tms/merchant/get';
  static const String addMerchantUrl =
      '$demoGtmsBaseUrl/api/ina/tms/merchant/add';
  static const String updateMerchantUrl =
      '$demoGtmsBaseUrl/api/ina/tms/merchant/update';
  static const String deleteMerchantUrl =
      '$demoGtmsBaseUrl/api/ina/tms/merchant/delete';
  static const String createMaxRkiCountRequestUrl =
      '$demoGtmsBaseUrl/api/ina/tms/makerChecker/maxRkiCountRequest/create';
  static const String getAllMerchantAssociatedStoresUrl =
      '$demoGtmsBaseUrl/api/ina/tms/store/getAllMerchantAssociatedStores';
  static const String addStoreUrl = '$demoGtmsBaseUrl/api/ina/tms/store/add';
  static const String getAllModelsAssociatedWithMerchantUrl =
      '$demoGtmsBaseUrl/api/ina/tms/model/getAllModelsAssociatedWithMerchant';
  static const String getAllDevicesByStoreIdUrl =
      '$demoGtmsBaseUrl/api/ina/tms/device/getAllDevicesByStoreId';
  static const String getAllModelsAssociatedWithStoreUrl =
      '$demoGtmsBaseUrl/api/ina/tms/model/getAllModelsAssociatedWithStore';
  static const String getPackageFilesByMerchantIdUrl =
      '$demoGtmsBaseUrl/api/ina/tms/packageFiles/getByMerchantId';
  static const String createMaxDeviceCountRequestUrl =
      '$demoGtmsBaseUrl/api/ina/tms/makerChecker/maxDeviceCountRequest/create';

  // Reports Endpoints
  static const String getDeviceConnectionsReportUrl =
      '$demoGtmsBaseUrl/api/ina/tms/reports/getDeviceConnectionsReport';
  static const String getDeviceSearchReportUrl =
      '$demoGtmsBaseUrl/api/ina/tms/reports/getDeviceSearchReport';
  static const String getDeviceParameterStatusReportUrl =
      '$demoGtmsBaseUrl/api/ina/tms/reports/getDeviceParameterStatusReport';
  static const String getDeviceSwapReportUrl =
      '$demoGtmsBaseUrl/api/ina/tms/reports/getDeviceSwapReport';
  static const String getDeviceAssociateAuditReportUrl =
      '$demoGtmsBaseUrl/api/ina/tms/reports/getDeviceAssociateAuditReport';
  static const String getAllRkiKeysActionStatusUrl =
      '$demoGtmsBaseUrl/api/ina/tms/scheduleRki/getAllRkiKeysActionStatus';
  static const String fetchAllMaxDeviceCountRequestsUrl =
      '$demoGtmsBaseUrl/api/ina/tms/makerChecker/maxDeviceCountRequest/fetchAll';

  // Device Overview & Detail Reports Endpoints
  static const String getDeviceOverviewBySerialNumberUrl =
      '$demoGtmsBaseUrl/api/ina/tms/reports/getDeviceOverviewBySerialNumber';
  static const String getTrafficGraphReportUrl =
      '$demoGtmsBaseUrl/api/ina/tms/reports/getTrafficGraphReport';
  static const String getActivityGraphReportUrl =
      '$demoGtmsBaseUrl/api/ina/tms/reports/getActivityGraphReport';
  static const String getSignalStrengthReportUrl =
      '$demoGtmsBaseUrl/api/ina/tms/reports/getSignalStrengthReport';
  static const String getDeviceAssociatedAcquirersUrl =
      '$demoGtmsBaseUrl/api/ina/tms/acquirerTxn/getDeviceAssociatedAcquirers';
  static const String getDeviceHeartBeatReportBySerialNumberUrl =
      '$demoGtmsBaseUrl/api/ina/tms/reports/getDeviceHeartBeatReportBySerialNumber';

  // Default API Headers
  static Map<String, String> headers({String? token}) {
    final map = <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
    if (token != null && token.isNotEmpty) {
      map['Authorization'] = 'Bearer $token';
    }
    return map;
  }
}
