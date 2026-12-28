import 'app_assets.dart';
import 'app_strings.dart';

class AppConstants {
  static const String appName = AppStrings.appName;
  static const String logoAsset = AppAssets.appLogo;

  // Shared Preferences Keys
  static const String keyAccessToken = 'access_token';
  static const String keyRefreshToken = 'refresh_token';
  static const String keyIdToken = 'id_token';
  static const String keySessionKeyId = 'session_key_id';
  static const String keyClientRoles = 'client_roles';
  static const String keyUserName = 'user_name';
  static const String keyUserEmail = 'user_email';
  static const String keyPreferredUsername = 'preferred_username';
  static const String keyUserId = 'user_id';
  static const String keyIsLoggedIn = 'is_logged_in';

  // Navigation & Sidebar Labels
  static const String drawerTitle = AppStrings.drawerTitle;
  static const String drawerSubtitle = AppStrings.drawerSubtitle;
  static const String navHome = AppStrings.navHome;
  static const String navDeviceManagement = AppStrings.navDeviceManagement;
  static const String navDevices = AppStrings.navDevices;
  static const String navModel = AppStrings.navModel;
  static const String navAdministration = AppStrings.navAdministration;
  static const String navMerchants = AppStrings.navMerchants;
  static const String navUserManagement = AppStrings.navUserManagement;
  static const String navUsersManagement = AppStrings.navUsersManagement;
  static const String navRolesManagement = AppStrings.navRolesManagement;
  static const String navAcquirers = AppStrings.navAcquirers;
  static const String navReports = AppStrings.navReports;
  static const String navDeviceConnectionReport = AppStrings.navDeviceConnectionReport;
  static const String navDeviceHeartBeatHistory = AppStrings.navDeviceHeartBeatHistory;
  static const String navDeviceSearchReport = AppStrings.navDeviceSearchReport;
  static const String navParametersStatus = AppStrings.navParametersStatus;
  static const String navSwapDeviceStatus = AppStrings.navSwapDeviceStatus;
  static const String navSystemAuditReport = AppStrings.navSystemAuditReport;
  static const String navRkiKeysStatus = AppStrings.navRkiKeysStatus;
  static const String navLogout = AppStrings.navLogout;
  static const String navHistory = AppStrings.navHistory;
  static const String navProfile = AppStrings.navProfile;
}
