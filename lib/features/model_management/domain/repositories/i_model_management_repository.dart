import 'dart:typed_data';
import '../../data/models/model_action_responses_model.dart';
import '../../data/models/models_response_model.dart';

abstract class IModelManagementRepository {
  Future<ModelsResponseModel> fetchAllModels();
  Future<ModelActionResponseModel> addModel({
    required String name,
    required String oem,
    required String description,
    String? filePath,
    Uint8List? fileBytes,
    String? fileName,
  });
  Future<ModelActionResponseModel> updateModel({
    required String id,
    required String name,
    required String oem,
    required String description,
    String? filePath,
    Uint8List? fileBytes,
    String? fileName,
  });
  Future<ModelActionResponseModel> deleteModel(String id);
}
