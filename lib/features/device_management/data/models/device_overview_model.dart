class DeviceOverviewModel {
  final String totalStorage;
  final String currentStorage;
  final int batteryStatus;
  final String longitude;
  final String latitude;
  final double totalTraffic;
  final String serialNumber;
  final int terminalCreationTime;
  final int lastBootTime;
  final String simCardSerialNumber;
  final String phoneNumber;
  final String networkOperator;
  final String apn;
  final String imei;
  final String ipConfig;
  final bool batteryRedAlert;
  final bool batteryYellowAlert;
  final String batteryHealth;
  final int batteryCycle;
  final String model;
  final String screenResolution;
  final String appFailureInfo;
  final String appVersion;
  final String appReleaseInfo;
  final String onlineStatus;
  final Map<String, double> activityGraph;
  final Map<String, double> trafficGraph;
  final Map<String, double> signalGraph;
  final List<InstalledAppItemModel> installedAppsList;

  DeviceOverviewModel({
    this.totalStorage = 'Unknown',
    this.currentStorage = 'Unknown',
    this.batteryStatus = 0,
    this.longitude = '0.00000',
    this.latitude = '0.00000',
    this.totalTraffic = 0.0,
    this.serialNumber = '',
    this.terminalCreationTime = 0,
    this.lastBootTime = 0,
    this.simCardSerialNumber = 'Unknown',
    this.phoneNumber = 'Unknown',
    this.networkOperator = 'No SIM',
    this.apn = 'Unknown',
    this.imei = 'Unknown',
    this.ipConfig = 'Unknown',
    this.batteryRedAlert = false,
    this.batteryYellowAlert = false,
    this.batteryHealth = '0',
    this.batteryCycle = 0,
    this.model = '',
    this.screenResolution = '',
    this.appFailureInfo = 'No Failure',
    this.appVersion = '',
    this.appReleaseInfo = '',
    this.onlineStatus = '',
    this.activityGraph = const {},
    this.trafficGraph = const {},
    this.signalGraph = const {},
    this.installedAppsList = const [],
  });

  factory DeviceOverviewModel.fromJson(Map<String, dynamic> json) {
    final data = json['outputData'] as Map<String, dynamic>? ?? json;

    Map<String, double> parseGraphMap(dynamic map) {
      if (map is Map) {
        return map.map((key, value) => MapEntry(
              key.toString(),
              (value as num?)?.toDouble() ?? 0.0,
            ));
      }
      return {};
    }

    List<InstalledAppItemModel> parseAppsList(dynamic list) {
      if (list is List) {
        return list
            .map((item) => InstalledAppItemModel.fromJson(item as Map<String, dynamic>))
            .toList();
      }
      return [];
    }

    return DeviceOverviewModel(
      totalStorage: data['totalStorage']?.toString() ?? 'Unknown',
      currentStorage: data['currentStorage']?.toString() ?? 'Unknown',
      batteryStatus: (data['batteryStatus'] as num?)?.toInt() ?? 0,
      longitude: data['longitude']?.toString() ?? '0.00000',
      latitude: data['latitude']?.toString() ?? '0.00000',
      totalTraffic: (data['totalTraffic'] as num?)?.toDouble() ?? 0.0,
      serialNumber: data['serialNumber']?.toString() ?? '',
      terminalCreationTime: (data['terminalCreationTime'] as num?)?.toInt() ?? 0,
      lastBootTime: (data['lastBootTime'] as num?)?.toInt() ?? 0,
      simCardSerialNumber: data['simCardSerialNumber']?.toString() ?? 'Unknown',
      phoneNumber: data['phoneNumber']?.toString() ?? 'Unknown',
      networkOperator: data['networkOperator']?.toString() ?? 'No SIM',
      apn: data['apn']?.toString() ?? 'Unknown',
      imei: data['imei']?.toString() ?? 'Unknown',
      ipConfig: data['ipConfig']?.toString() ?? 'Unknown',
      batteryRedAlert: data['batteryRedAlert'] as bool? ?? false,
      batteryYellowAlert: data['batteryYellowAlert'] as bool? ?? false,
      batteryHealth: data['batteryHealth']?.toString() ?? '0',
      batteryCycle: (data['batteryCycle'] as num?)?.toInt() ?? 0,
      model: data['model']?.toString() ?? '',
      screenResolution: data['screenResolution']?.toString() ?? '',
      appFailureInfo: data['appFailureInfo']?.toString() ?? 'No Failure',
      appVersion: data['appVersion']?.toString() ?? '',
      appReleaseInfo: data['appReleaseInfo']?.toString() ?? '',
      onlineStatus: data['onlineStatus']?.toString() ?? '',
      activityGraph: parseGraphMap(data['activityGraph']),
      trafficGraph: parseGraphMap(data['trafficGraph']),
      signalGraph: parseGraphMap(data['signalGraph']),
      installedAppsList: parseAppsList(data['installedAppsList']),
    );
  }

  bool get isOnline {
    final normalized = onlineStatus.trim().toUpperCase();
    return normalized == 'ONLINE' || normalized == 'CONNECTED';
  }
}

class InstalledAppItemModel {
  final String appName;
  final String appSize;
  final String appType;
  final String appVersion;
  final String installedDate;
  final String packageName;
  final String buildNumber;

  InstalledAppItemModel({
    this.appName = '',
    this.appSize = '',
    this.appType = '',
    this.appVersion = '',
    this.installedDate = '',
    this.packageName = '',
    this.buildNumber = '',
  });

  factory InstalledAppItemModel.fromJson(Map<String, dynamic> json) {
    return InstalledAppItemModel(
      appName: json['appName']?.toString() ?? '',
      appSize: json['appSize']?.toString() ?? '',
      appType: json['appType']?.toString() ?? '',
      appVersion: json['appVersion']?.toString() ?? '',
      installedDate: json['installedDate']?.toString() ?? '',
      packageName: json['packageName']?.toString() ?? '',
      buildNumber: json['buildNumber']?.toString() ?? '',
    );
  }
}
