import 'package:dio/dio.dart';

import '../../core/api/api_client.dart';

class MarketplaceRepository {
  MarketplaceRepository(this.client);
  final ApiClient client;
  Future<Response<dynamic>> browse({
    String? query,
    String? category,
    double? minPrice,
    double? maxPrice,
    double? minQty,
    bool availableOnly = false,
    String sort = 'newest',
    int page = 0,
    int size = 20,
  }) => client.dio.get(
    '/listings',
    queryParameters: {
      'q': query,
      'category': category,
      'minPrice': minPrice,
      'maxPrice': maxPrice,
      'minQty': minQty,
      'availableOnly': availableOnly,
      'sort': sort,
      'page': page,
      'size': size,
    },
  );
  Future<Response<dynamic>> get(String id) => client.dio.get('/listings/$id');
  Future<Response<dynamic>> mine() => client.dio.get('/listings/mine');
  Future<Response<dynamic>> create(Map<String, dynamic> data) =>
      client.dio.post('/listings', data: data);
  Future<Response<dynamic>> update(String id, Map<String, dynamic> data) =>
      client.dio.patch('/listings/$id', data: data);
  Future<void> close(String id) async {
    await client.dio.post('/listings/$id/close');
  }
}
