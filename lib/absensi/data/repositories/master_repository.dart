import '../../core/config/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../models/batch_model.dart';
import '../models/training_model.dart';
import '../models/user_model.dart';

/// Repository data master: trainings, batches, users.
class MasterRepository {
  final DioClient _client;

  MasterRepository(this._client);

  Future<List<TrainingModel>> trainings() async {
    final data = await _client.get(ApiEndpoints.trainings);
    if (data is! List) return [];
    return data
        .map((e) => TrainingModel.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<TrainingModel> trainingDetail(int id) async {
    final data = await _client.get(ApiEndpoints.trainingDetail(id));
    return TrainingModel.fromJson((data as Map).cast<String, dynamic>());
  }

  Future<List<BatchModel>> batches() async {
    final data = await _client.get(ApiEndpoints.batches);
    if (data is! List) return [];
    return data
        .map((e) => BatchModel.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
  }

  Future<List<UserModel>> users() async {
    final data = await _client.get(ApiEndpoints.users);
    if (data is! List) return [];
    return data
        .map((e) => UserModel.fromJson((e as Map).cast<String, dynamic>()))
        .toList();
  }
}
