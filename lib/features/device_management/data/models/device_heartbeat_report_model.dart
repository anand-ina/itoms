import 'device_overview_model.dart';

class DeviceHeartBeatReportModel {
  final String id;
  final String serialNumber;
  final int batteryStatus;
  final String longitude;
  final String latitude;
  final int tapCount;
  final String osVersion;
  final int insertCount;
  final int swipeCount;
  final String simCardSerialNumber;
  final String simCardNetworkOperator;
  final String apn;
  final String phoneNumber;
  final String imei;
  final String ipAddress;
  final double signalsStrength;
  final String screenDim;
  final String batteryHealth;
  final int batteryCycle;
  final int networkTraffic;
  final String totalStorage;
  final String currentStorage;
  final String deviceStatus;
  final int cpuUsage;
  final int ramUsage;
  final int batteryUsage;
  final String model;
  final String merchantName;
  final String storeName;
  final String screenResolution;
  final String appFailureInfo;
  final String appVersion;
  final String appReleaseInfo;
  final int createdTs;
  final int updatedTs;
  final List<InstalledAppItemModel> installedAppsList;

  DeviceHeartBeatReportModel({
    this.id = '',
    this.serialNumber = '',
    this.batteryStatus = 0,
    this.longitude = '0.00000',
    this.latitude = '0.00000',
    this.tapCount = 0,
    this.osVersion = '',
    this.insertCount = 0,
    this.swipeCount = 0,
    this.simCardSerialNumber = 'Unknown',
    this.simCardNetworkOperator = 'No SIM',
    this.apn = 'Unknown',
    this.phoneNumber = 'Unknown',
    this.imei = 'Unknown',
    this.ipAddress = 'Unknown',
    this.signalsStrength = 0.0,
    this.screenDim = '-1',
    this.batteryHealth = '0',
    this.batteryCycle = 0,
    this.networkTraffic = 0,
    this.totalStorage = 'Unknown',
    this.currentStorage = 'Unknown',
    this.deviceStatus = 'ACTIVE',
    this.cpuUsage = 0,
    this.ramUsage = 0,
    this.batteryUsage = 0,
    this.model = '',
    this.merchantName = '',
    this.storeName = '',
    this.screenResolution = '',
    this.appFailureInfo = 'No Failure',
    this.appVersion = '',
    this.appReleaseInfo = '',
    this.createdTs = 0,
    this.updatedTs = 0,
    this.installedAppsList = const [],
  });

  factory DeviceHeartBeatReportModel.fromJson(Map<String, dynamic> json) {
    List<InstalledAppItemModel> parseAppsList(dynamic list) {
      if (list is List) {
        return list
            .map((item) => InstalledAppItemModel.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      return [];
    }

    return DeviceHeartBeatReportModel(
      id: json['id']?.toString() ?? '',
      serialNumber: json['serialNumber']?.toString() ?? '',
      batteryStatus: (json['batteryStatus'] as num?)?.toInt() ?? 0,
      longitude: json['longitude']?.toString() ?? '0.00000',
      latitude: json['latitude']?.toString() ?? '0.00000',
      tapCount: (json['tapCount'] as num?)?.toInt() ?? 0,
      osVersion: json['osVersion']?.toString() ?? '',
      insertCount: (json['insertCount'] as num?)?.toInt() ?? 0,
      swipeCount: (json['swipeCount'] as num?)?.toInt() ?? 0,
      simCardSerialNumber: json['simCardSerialNumber']?.toString() ?? 'Unknown',
      simCardNetworkOperator: json['simCardNetworkOperator']?.toString() ?? 'No SIM',
      apn: json['apn']?.toString() ?? 'Unknown',
      phoneNumber: json['phoneNumber']?.toString() ?? 'Unknown',
      imei: json['imei']?.toString() ?? 'Unknown',
      ipAddress: json['ipAddress']?.toString() ?? 'Unknown',
      signalsStrength: (json['signalsStrength'] as num?)?.toDouble() ?? 0.0,
      screenDim: json['screenDim']?.toString() ?? '-1',
      batteryHealth: json['batteryHealth']?.toString() ?? '0',
      batteryCycle: (json['batteryCycle'] as num?)?.toInt() ?? 0,
      networkTraffic: (json['networkTraffic'] as num?)?.toInt() ?? 0,
      totalStorage: json['totalStorage']?.toString() ?? 'Unknown',
      currentStorage: json['currentStorage']?.toString() ?? 'Unknown',
      deviceStatus: json['deviceStatus']?.toString() ?? 'ACTIVE',
      cpuUsage: (json['cpuUsage'] as num?)?.toInt() ?? 0,
      ramUsage: (json['ramUsage'] as num?)?.toInt() ?? 0,
      batteryUsage: (json['batteryUsage'] as num?)?.toInt() ?? 0,
      model: json['model']?.toString() ?? '',
      merchantName: json['merchantName']?.toString() ?? '',
      storeName: json['storeName']?.toString() ?? '',
      screenResolution: json['screenResolution']?.toString() ?? '',
      appFailureInfo: json['appFailureInfo']?.toString() ?? 'No Failure',
      appVersion: json['appVersion']?.toString() ?? '',
      appReleaseInfo: json['appReleaseInfo']?.toString() ?? '',
      createdTs: (json['createdTs'] as num?)?.toInt() ?? 0,
      updatedTs: (json['updatedTs'] as num?)?.toInt() ?? 0,
      installedAppsList: parseAppsList(json['installedAppsList']),
    );
  }

  static List<DeviceHeartBeatReportModel> fromJsonList(dynamic json) {
    if (json is List) {
      return json
          .map((item) => DeviceHeartBeatReportModel.fromJson(item as Map<String, dynamic>))
          .toList();
    }
    return [];
  }
}
