import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:farm_mobile/core/api/api_client.dart';
import 'package:farm_mobile/core/config/app_config.dart';
import 'package:farm_mobile/core/l10n/farm_language.dart';
import 'package:farm_mobile/data/repositories/marketplace_repository.dart';
import 'package:farm_mobile/data/repositories/order_repository.dart';
import 'package:farm_mobile/data/repositories/payment_dashboard_repository.dart';
import 'package:farm_mobile/features/farmer/live_sales_page.dart';
import 'package:farm_mobile/features/marketplace/live_marketplace_page.dart';
import 'package:farm_mobile/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';

class _MockAdapter implements HttpClientAdapter {
  _MockAdapter({this.responses = const {}});

  final Map<String, (int, String)> responses;
  final requests = <String>[];

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add('${options.method} ${options.path}');
    final (status, body) =
        responses['${options.path}?page=${options.queryParameters['page']}'] ??
        responses[options.path] ??
        (
          200,
          '{"content":[{"id":"listing-1","title":"Fresh rice","price":2.5,"currency":"USD","availableQty":10,"unit":"kg","status":"ACTIVE","farmerEmail":"farmer@example.test","category":"Rice","location":"Kandal"}],"totalElements":1}',
        );
    return ResponseBody.fromString(
      body,
      status,
      headers: {
        Headers.contentTypeHeader: [Headers.jsonContentType],
      },
    );
  }

  @override
  void close({bool force = false}) {}
}

void main() {
  setUp(() => FlutterSecureStorage.setMockInitialValues({}));
  testWidgets('LIVE marketplace appends the next catalog page', (tester) async {
    final client = ApiClient(
      config: const AppConfig(
        mode: AppMode.live,
        baseUrl: 'https://api.example.test/api/v1',
      ),
    );
    client.dio.interceptors.clear();
    client.dio.httpClientAdapter = _MockAdapter(
      responses: {
        '/listings?page=0': (
          200,
          '{"content":[{"id":"1","title":"Fresh rice"}],"last":false}',
        ),
        '/listings?page=1': (
          200,
          '{"content":[{"id":"2","title":"Fresh mangoes"}],"last":true}',
        ),
      },
    );
    addTearDown(() => client.dio.close(force: true));
    await tester.pumpWidget(
      MaterialApp(
        home: LiveMarketplacePage(
          marketplace: MarketplaceRepository(client),
          orders: OrderRepository(client),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Load more'));
    await tester.pumpAndSettle();
    expect(find.text('Fresh rice'), findsOneWidget);
    expect(find.text('Fresh mangoes'), findsOneWidget);
    expect(find.text('Load more'), findsNothing);
  });
  testWidgets('Buyer can correct an order quantity above stock', (
    tester,
  ) async {
    FlutterSecureStorage.setMockInitialValues({'farmz.language': 'en'});
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const FarmZApp());
    await tester.pumpAndSettle();
    final request = find.text('Request').first;
    await tester.ensureVisible(request);
    await tester.tap(request);
    await tester.pumpAndSettle();
    final field = find.byType(TextFormField);
    await tester.enterText(field, '121');
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    expect(find.text('Invalid quantity'), findsOneWidget);
    await tester.enterText(field, '2');
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.textContaining('created'), findsOneWidget);
  });
  testWidgets('FarmZ demo shell renders and switches roles', (
    WidgetTester tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const FarmZApp());
    expect(find.byType(CupertinoTabBar), findsOneWidget);
    expect(find.text('ទីផ្សារ'), findsWidgets);
    expect(find.text('បន្លែសរីរាង្គ'), findsOneWidget);
    await tester.tap(
      find.byTooltip(
        MaterialLocalizations.of(tester.element(find.byType(AppBar).first))
            .openAppDrawerTooltip,
      ),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('DEMO MODE'), findsOneWidget);
    await tester.tap(find.text('កសិករ'));
    await tester.pumpAndSettle();
    expect(find.text('ទំព័រដើម'), findsWidgets);
    await tester.tap(
      find.descendant(
        of: find.byType(CupertinoTabBar),
        matching: find.text('គណនី'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('គណនីសាកល្បង'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'Demo switches languages, translates sample data and saves the selection',
    (tester) async {
      await tester.pumpWidget(const FarmZApp());
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('ភាសា'));
      await tester.pumpAndSettle();
      await tester.tap(
        find.ancestor(
          of: find.text('English'),
          matching: find.byType(CheckedPopupMenuItem<FarmLocale>),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('Market'), findsWidgets);
      expect(find.text('Organic vegetables'), findsOneWidget);
      await tester.enterText(find.byType(TextField), 'tomatoes');
      await tester.pumpAndSettle();
      expect(find.text('Fresh tomatoes'), findsOneWidget);
      expect(find.text('Organic vegetables'), findsNothing);

      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pumpWidget(const FarmZApp());
      await tester.pumpAndSettle();
      expect(find.text('Market'), findsWidgets);
    },
  );

  testWidgets('LIVE sign-in switches between Khmer and English', (
    tester,
  ) async {
    await tester.pumpWidget(
      const FarmZApp(
        config: AppConfig(
          mode: AppMode.live,
          baseUrl: 'https://api.example.test/api/v1',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ចូលគណនីរបស់អ្នក'), findsOneWidget);
    await tester.tap(find.byTooltip('ភាសា'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.ancestor(
        of: find.text('English'),
        matching: find.byType(CheckedPopupMenuItem<FarmLocale>),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Sign in to your account'), findsOneWidget);
    await tester.tap(find.byTooltip('Language'));
    await tester.pumpAndSettle();
    await tester.tap(
      find.ancestor(
        of: find.text('ខ្មែរ'),
        matching: find.byType(CheckedPopupMenuItem<FarmLocale>),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('ចូលគណនីរបស់អ្នក'), findsOneWidget);
  });

  testWidgets('LIVE dashboard shows available data if listings fail', (
    tester,
  ) async {
    final client = ApiClient(
      config: const AppConfig(
        mode: AppMode.live,
        baseUrl: 'https://api.example.test/api/v1',
      ),
    );
    final adapter = _MockAdapter(
      responses: {
        '/farmer/sales': (
          200,
          '{"verifiedSales":35.5,"outstandingPayments":8,"completedOrders":1,"recentTransactions":[{"orderId":"order-1","status":"COMPLETED","amount":35.5,"currency":"USD"}]}',
        ),
        '/listings/mine': (503, '{}'),
        '/orders': (200, '[{"status":"REQUESTED"},{"status":"ACCEPTED"}]'),
      },
    );
    client.dio.httpClientAdapter = adapter;
    client.dio.interceptors.clear();
    addTearDown(() => client.dio.close(force: true));
    var openedOrders = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LiveSalesPage(
            dashboard: DashboardRepository(client),
            marketplace: MarketplaceRepository(client),
            orders: OrderRepository(client),
            active: true,
            onListings: () {},
            onOrders: () => openedOrders = true,
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      adapter.requests,
      containsAll(['GET /farmer/sales', 'GET /listings/mine', 'GET /orders']),
    );
    expect(find.text('35.5'), findsOneWidget);
    expect(
      find.text('Some dashboard data could not be loaded.'),
      findsOneWidget,
    );
    await tester.tap(find.text('View orders'));
    expect(openedOrders, isTrue);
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
