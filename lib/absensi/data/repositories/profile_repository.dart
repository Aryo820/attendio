import '../../core/config/api_endpoints.dart';
import '../../core/network/dio_client.dart';
import '../models/user_model.dart';

/// Repository profil & device token.
class ProfileRepository {
  final DioClient _client;

  ProfileRepository(this._client);

  Future<UserModel> getProfile() async {
    final data = await _client.get(ApiEndpoints.profile);
    return UserModel.fromJson((data as Map).cast<String, dynamic>());
  }

  Future<UserModel> updateName(String name) async {
    final data = await _client.put(ApiEndpoints.profile, data: {'name': name});
    return UserModel.fromJson((data as Map).cast<String, dynamic>());
  }

  /// [base64Photo] harus dalam format `data:image/png;base64,....`.
  Future<String?> updatePhoto(String base64Photo) async {
    final data = await _client.put(
      ApiEndpoints.profilePhoto,
      data: {'profile_photo': base64Photo},
    );
    if (data is Map) return data['profile_photo'] as String?;
    return null;
  }

  Future<String> saveDeviceToken(String playerId) async {
    final res = await _client.raw('POST', ApiEndpoints.deviceToken, data: {
      'player_id': playerId,
    });
    return (res['message'] ?? 'Player ID disimpan') as String;
  }
}
