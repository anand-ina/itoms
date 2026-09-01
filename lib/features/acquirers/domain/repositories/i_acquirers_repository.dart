import '../../data/models/acquirers_response_model.dart';

abstract class IAcquirersRepository {
  Future<AcquirersResponseModel> fetchAllAcquirers();
  Future<bool> addAcquirer(Map<String, dynamic> acquirerInfo);
  Future<bool> updateAcquirer(String id, Map<String, dynamic> acquirerInfo);
  Future<bool> deleteAcquirer(String id);
}
