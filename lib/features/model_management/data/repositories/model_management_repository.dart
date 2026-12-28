import 'dart:convert';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/app_exception.dart';
import '../../../../core/network/api_client.dart';
import '../../domain/repositories/i_model_management_repository.dart';
import '../models/model_action_responses_model.dart';
import '../models/models_response_model.dart';

class ModelManagementRepository implements IModelManagementRepository {
  final ApiClient _apiClient;

  ModelManagementRepository({ApiClient? apiClient}) : _apiClient = apiClient ?? ApiClient();

  Map<String, dynamic> get _contextPayload => {
        'apiInContext': {
          'inputRefId': 'REF-${DateTime.now().millisecondsSinceEpoch}',
          'timeStamp': DateTime.now().toUtc().toIso8601String(),
        },
      };

  @override
  Future<ModelsResponseModel> fetchAllModels() async {
    try {
      final response = await _apiClient.post(
        ApiConstants.getAllModelsUrl,
        data: _contextPayload,
      );

      if (response.statusCode == 200 && response.data != null) {
        return ModelsResponseModel.fromJson(response.data as Map<String, dynamic>);
      }
      return ModelsResponseModel(
        code: '500',
        message: 'Failed to fetch models',
        models: [],
      );
    } catch (e) {
      if (e is AppException) {
        return ModelsResponseModel(
          code: (e.statusCode ?? 500).toString(),
          message: e.message,
          models: [],
        );
      }
      return ModelsResponseModel(
        code: '500',
        message: e.toString().replaceAll('Exception: ', ''),
        models: [],
      );
    }
  }

  Future<FormData> _buildModelFormData({
    required Map<String, dynamic> jsonPayload,
    String? filePath,
    Uint8List? fileBytes,
    String? fileName,
    bool includeNullLogoWhenMissing = false,
  }) async {
    final formData = FormData();
    formData.files.add(
      MapEntry(
        'data',
        MultipartFile.fromString(
          jsonEncode(jsonPayload),
          filename: 'blob',
          contentType: DioMediaType('application', 'json'),
        ),
      ),
    );

    final resolvedName = (fileName != null && fileName.isNotEmpty)
        ? fileName
        : 'logo.png';
    final mediaType = _imageMediaType(resolvedName);

    if (fileBytes != null) {
      formData.files.add(
        MapEntry(
          'modelLogo',
          MultipartFile.fromBytes(
            fileBytes,
            filename: resolvedName,
            contentType: mediaType,
          ),
        ),
      );
    } else if (filePath != null && filePath.isNotEmpty) {
      formData.files.add(
        MapEntry(
          'modelLogo',
          await MultipartFile.fromFile(
            filePath,
            filename: resolvedName,
            contentType: mediaType,
          ),
        ),
      );
    } else if (includeNullLogoWhenMissing) {
      formData.fields.add(const MapEntry('modelLogo', 'null'));
    }

    return formData;
  }

  DioMediaType _imageMediaType(String fileName) {
    final lower = fileName.toLowerCase();
    if (lower.endsWith('.jpg') || lower.endsWith('.jpeg')) {
      return DioMediaType('image', 'jpeg');
    }
    return DioMediaType('image', 'png');
  }

  @override
  Future<ModelActionResponseModel> addModel({
    required String name,
    required String oem,
    required String description,
    String? filePath,
    Uint8List? fileBytes,
    String? fileName,
  }) async {
    try {
      final jsonPayload = {
        ..._contextPayload,
        'modelInfo': {
          'name': name,
          'description': description,
          'oem': oem,
        },
        'eventType': 'MODEL',
        'eventSubType': 'CREATE',
      };

      final formData = await _buildModelFormData(
        jsonPayload: jsonPayload,
        filePath: filePath,
        fileBytes: fileBytes,
        fileName: fileName,
      );

      final response = await _apiClient.post(
        ApiConstants.addModelUrl,
        data: formData,
      );

      if (response.statusCode == 200 && response.data != null) {
        return ModelActionResponseModel.fromJson(response.data as Map<String, dynamic>);
      }
      return ModelActionResponseModel(
        code: '500',
        message: 'Failed to add model',
      );
    } catch (e) {
      if (e is AppException) {
        return ModelActionResponseModel(
          code: (e.statusCode ?? 400).toString(),
          message: e.message,
        );
      }
      return ModelActionResponseModel(
        code: '500',
        message: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  @override
  Future<ModelActionResponseModel> updateModel({
    required String id,
    required String name,
    required String description,
    String? filePath,
    Uint8List? fileBytes,
    String? fileName,
  }) async {
    try {
      final jsonPayload = <String, dynamic>{
        ..._contextPayload,
        'description': description,
        'name': name,
        'gtmsCommonRequest': {'id': id},
        'eventType': 'MODEL',
        'eventSubType': 'UPDATE',
      };

      final formData = await _buildModelFormData(
        jsonPayload: jsonPayload,
        filePath: filePath,
        fileBytes: fileBytes,
        fileName: fileName,
        includeNullLogoWhenMissing: true,
      );

      final response = await _apiClient.post(
        ApiConstants.updateModelUrl,
        data: formData,
      );

      if (response.statusCode == 200 && response.data != null) {
        return ModelActionResponseModel.fromJson(response.data as Map<String, dynamic>);
      }
      return ModelActionResponseModel(
        code: '500',
        message: 'Failed to update model',
      );
    } catch (e) {
      if (e is AppException) {
        return ModelActionResponseModel(
          code: (e.statusCode ?? 400).toString(),
          message: e.message,
        );
      }
      return ModelActionResponseModel(
        code: '500',
        message: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }

  @override
  Future<ModelActionResponseModel> deleteModel(String id) async {
    try {
      final payload = {
        ..._contextPayload,
        'gtmsCommonRequest': {'id': id},
        'eventType': 'MODEL',
        'eventSubType': 'DELETE',
      };

      final response = await _apiClient.post(
        ApiConstants.deleteModelUrl,
        data: payload,
      );

      if (response.statusCode == 200 && response.data != null) {
        return ModelActionResponseModel.fromJson(response.data as Map<String, dynamic>);
      }
      return ModelActionResponseModel(
        code: '500',
        message: 'Failed to delete model',
      );
    } catch (e) {
      if (e is AppException) {
        return ModelActionResponseModel(
          code: (e.statusCode ?? 400).toString(),
          message: e.message,
        );
      }
      return ModelActionResponseModel(
        code: '500',
        message: e.toString().replaceAll('Exception: ', ''),
      );
    }
  }
}
