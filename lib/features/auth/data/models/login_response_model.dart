class LoginResponseModel {
  final ApiOutContext? apiOutContext;
  final KeyCloakTokenData? keyCloakTokenData;
  final String? sessionKeyId;
  final List<String>? clientRoles;

  LoginResponseModel({
    this.apiOutContext,
    this.keyCloakTokenData,
    this.sessionKeyId,
    this.clientRoles,
  });

  factory LoginResponseModel.fromJson(Map<String, dynamic> json) {
    return LoginResponseModel(
      apiOutContext: json['apiOutContext'] != null
          ? ApiOutContext.fromJson(json['apiOutContext'])
          : null,
      keyCloakTokenData: json['keyCloakTokenData'] != null
          ? KeyCloakTokenData.fromJson(json['keyCloakTokenData'])
          : null,
      sessionKeyId: json['sessionKeyId'] as String?,
      clientRoles: json['clientRoles'] != null
          ? List<String>.from(json['clientRoles'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'apiOutContext': apiOutContext?.toJson(),
      'keyCloakTokenData': keyCloakTokenData?.toJson(),
      'sessionKeyId': sessionKeyId,
      'clientRoles': clientRoles,
    };
  }
}

class ApiOutContext {
  final String? timeStamp;
  final String? outputRefId;
  final String? code;
  final String? status;
  final String? message;

  ApiOutContext({
    this.timeStamp,
    this.outputRefId,
    this.code,
    this.status,
    this.message,
  });

  factory ApiOutContext.fromJson(Map<String, dynamic> json) {
    return ApiOutContext(
      timeStamp: json['timeStamp'] as String?,
      outputRefId: json['outputRefId'] as String?,
      code: json['code'] as String?,
      status: json['status'] as String?,
      message: json['message'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'timeStamp': timeStamp,
      'outputRefId': outputRefId,
      'code': code,
      'status': status,
      'message': message,
    };
  }
}

class KeyCloakTokenData {
  final String? accessToken;
  final int? expiresIn;
  final int? refreshExpiresIn;
  final String? refreshToken;
  final String? tokenType;
  final String? idToken;
  final String? sessionState;
  final String? scope;

  KeyCloakTokenData({
    this.accessToken,
    this.expiresIn,
    this.refreshExpiresIn,
    this.refreshToken,
    this.tokenType,
    this.idToken,
    this.sessionState,
    this.scope,
  });

  factory KeyCloakTokenData.fromJson(Map<String, dynamic> json) {
    return KeyCloakTokenData(
      accessToken: json['access_token'] as String?,
      expiresIn: json['expires_in'] as int?,
      refreshExpiresIn: json['refresh_expires_in'] as int?,
      refreshToken: json['refresh_token'] as String?,
      tokenType: json['token_type'] as String?,
      idToken: json['id_token'] as String?,
      sessionState: json['session_state'] as String?,
      scope: json['scope'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'access_token': accessToken,
      'expires_in': expiresIn,
      'refresh_expires_in': refreshExpiresIn,
      'refresh_token': refreshToken,
      'token_type': tokenType,
      'id_token': idToken,
      'session_state': sessionState,
      'scope': scope,
    };
  }
}
