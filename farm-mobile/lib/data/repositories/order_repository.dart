import 'package:dio/dio.dart';

import '../../core/api/api_client.dart';

class OrderRepository {
  OrderRepository(this.client);
  final ApiClient client;
  Future<Response<dynamic>> list() => client.dio.get('/orders');
  Future<Response<dynamic>> get(String id) => client.dio.get('/orders/$id');
  Future<Response<dynamic>> create(String productId, double quantity) => client
      .dio
      .post('/orders', data: {'productId': productId, 'quantity': quantity});
  Future<Response<dynamic>> accept(String id) =>
      client.dio.post('/orders/$id/accept');
  Future<Response<dynamic>> decline(String id) =>
      client.dio.post('/orders/$id/decline');
  Future<Response<dynamic>> cancel(String id, {String? reason}) =>
      client.dio.post('/orders/$id/cancel', data: {'reason': reason});
  Future<Response<dynamic>> history(String id) =>
      client.dio.get('/orders/$id/history');
  Future<Response<dynamic>> confirmDelivery(
    String id,
    double quantity,
    bool confirm,
  ) => client.dio.post(
    '/orders/$id/delivery/confirm',
    data: {'deliveredQty': quantity, 'confirm': confirm},
  );
}
