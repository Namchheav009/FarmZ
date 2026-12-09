import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:farm_mobile/core/api/api_client.dart';
import 'package:farm_mobile/core/config/app_config.dart';
import 'package:farm_mobile/data/repositories/marketplace_repository.dart';
import 'package:farm_mobile/main.dart';
import 'package:flutter_test/flutter_test.dart';

class _MockAdapter implements HttpClientAdapter {
  final requests = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add('${options.method} ${options.path}');
    return ResponseBody.fromString(
      '{"content":[{"id":"listing-1","title":"Fresh rice","price":2.5,"currency":"USD","availableQty":10,"unit":"kg","status":"ACTIVE","farmerEmail":"farmer@example.test","category":"Rice","location":"Kandal"}],"totalElements":1}',
      200,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  testWidgets('AgriLink demo shell renders and switches roles', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const AgriLinkApp());
    expect(find.text('ទីផ្សារ'), findsWidgets);
    expect(find.text('បន្លែសរីរាង្គ'), findsOneWidget);
    await tester.tap(find.byTooltip('Open navigation menu'));
    await tester.pumpAndSettle();
    expect(find.textContaining('DEMO MODE'), findsOneWidget);
    await tester.tap(find.text('កសិករ'));
    await tester.pumpAndSettle();
    expect(find.text('ទំព័រដើម'), findsWidgets);
  });

  test(
    'LIVE marketplace repository requests the real listings endpoint',
    () async {
      final client = ApiClient(
        config: const AppConfig(
          mode: AppMode.live,
          baseUrl: 'https://api.example.test/api/v1',
        ),
      );
      final adapter = _MockAdapter();
      client.dio.httpClientAdapter = adapter;
      // Avoid platform secure-storage access in this isolated endpoint contract test.
      client.dio.interceptors.clear();
      final repository = MarketplaceRepository(client);
      final response = await repository.browse(query: 'rice', page: 1, size: 5);
      expect(adapter.requests, contains('GET /listings'));
      expect(response.data['content'][0]['id'], 'listing-1');
      expect(response.data['content'][0]['availableQty'], 10);
      client.dio.close(force: true);
    },
  );
}
