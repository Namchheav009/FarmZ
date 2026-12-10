import 'package:dio/dio.dart';

import '../../core/api/api_client.dart';

class ProfileRepository {
  ProfileRepository(this.client);
  final ApiClient client;
  Future<Response<dynamic>> me() => client.dio.get('/users/me');
  Future<Response<dynamic>> updateUser(Map<String, dynamic> data) =>
      client.dio.patch('/users/me', data: data);
  Future<void> savePersonalDetails({
    required String fullName,
    required String? dateOfBirth,
    required String? sex,
  }) async {
    await client.dio.put(
      '/users/me/personal-details',
      data: {'fullName': fullName, 'dateOfBirth': dateOfBirth, 'sex': sex},
    );
  }

  Future<void> changePassword(
    String currentPassword,
    String newPassword,
  ) async {
    await client.dio.post(
      '/users/me/change-password',
      data: {'currentPassword': currentPassword, 'newPassword': newPassword},
    );
  }

  Future<Response<dynamic>> saveFarmerProfile(
    String farmName,
    String? location,
  ) => client.dio.put(
    '/profiles/farmer',
    data: {'farmName': farmName, 'location': location},
  );
  Future<Response<dynamic>> farmerProfile(String id) =>
      client.dio.get('/profiles/farmer/$id');
  Future<Response<dynamic>> saveBuyerProfile(
    String buyerName,
    String? buyerType,
  ) => client.dio.put(
    '/profiles/buyer',
    data: {'buyerName': buyerName, 'buyerType': buyerType},
  );
  Future<Response<dynamic>> buyerProfile(String id) =>
      client.dio.get('/profiles/buyer/$id');
}
