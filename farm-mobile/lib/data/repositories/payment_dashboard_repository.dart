import 'package:dio/dio.dart';

import '../../core/api/api_client.dart';

class PaymentRepository {
  PaymentRepository(this.client);
  final ApiClient client;
  Future<Response<dynamic>> instructions(String orderId) =>
      client.dio.get('/orders/$orderId/payment-instructions');
  Future<Response<dynamic>> report(
    String orderId,
    String reference,
    double amount,
    String currency,
  ) => client.dio.post(
    '/orders/$orderId/payments/report',
    data: {'reference': reference, 'amount': amount, 'currency': currency},
  );
}

class DashboardRepository {
  DashboardRepository(this.client);
  final ApiClient client;
  Future<Response<dynamic>> farmerSales() => client.dio.get('/farmer/sales');
  Future<Response<dynamic>> adminDashboard() =>
      client.dio.get('/admin/dashboard');
}

class IssueRepository {
  IssueRepository(this.client);
  final ApiClient client;
  Future<Response<dynamic>> create(
    String reason, {
    String? listingId,
    String? orderId,
  }) => client.dio.post(
    '/reports',
    data: {'reason': reason, 'listingId': listingId, 'orderId': orderId},
  );
}
