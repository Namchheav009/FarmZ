import 'dart:typed_data';

import 'package:dio/dio.dart';
import 'package:farm_mobile/core/api/api_client.dart';
import 'package:farm_mobile/core/auth/token_storage.dart';
import 'package:farm_mobile/core/config/app_config.dart';
import 'package:farm_mobile/core/l10n/farm_language.dart';
import 'package:farm_mobile/data/repositories/auth_repository.dart';
import 'package:farm_mobile/features/auth/live_login_page.dart';
import 'package:farm_mobile/data/repositories/marketplace_repository.dart';
import 'package:farm_mobile/data/repositories/order_repository.dart';
import 'package:farm_mobile/data/repositories/payment_dashboard_repository.dart';
import 'package:farm_mobile/data/repositories/profile_repository.dart';
import 'package:farm_mobile/features/profile/live_profile_page.dart';
import 'package:farm_mobile/features/farmer/live_sales_page.dart';
import 'package:farm_mobile/features/farmer/live_listings_page.dart';
import 'package:farm_mobile/features/marketplace/live_marketplace_page.dart';
import 'package:farm_mobile/main.dart';
import 'package:farm_mobile/features/orders/live_orders_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

class _MockAdapter implements HttpClientAdapter {
  _MockAdapter({this.responses = const {}});

  final Map<String, (int, String)> responses;
  final requests = <String>[];
  Object? lastRequestData;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    requests.add('${options.method} ${options.path}');
    lastRequestData = options.data;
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

  for (final farmer in [true, false]) {
    testWidgets(
      'LIVE profile renders actual ${farmer ? 'Farmer' : 'Buyer'} data',
      (tester) async {
        await tester.binding.setSurfaceSize(Size(farmer ? 320 : 430, 760));
        addTearDown(() => tester.binding.setSurfaceSize(null));
        final client = ApiClient(
          config: AppConfig.live(baseUrl: 'https://api.example.test/api/v1'),
        );
        final adapter = _MockAdapter(
          responses: {
            '/users/me': (
              200,
              '{"id":"1","fullName":"សុខ ដារ៉ា","email":"grower@example.test"}',
            ),
            '/profiles/farmer/1': (
              200,
              '{"farmName":"សុខ ដារ៉ា កសិដ្ឋាន","location":"កំពង់ស្ពឺ"}',
            ),
            '/profiles/buyer/1': (404, '{}'),
            '/users/me/change-password': (204, ''),
            '/reports': (201, '{}'),
            '/listings/mine': (
              200,
              '[{"status":"ACTIVE"},{"status":"CLOSED"}]',
            ),
            '/orders': (
              200,
              '[{"id":"active-1","status":"ACCEPTED"},{"id":"completed-1","status":"COMPLETED","finalTotal":12,"currency":"USD"},{"id":"cancelled-1","status":"CANCELLED"}]',
            ),
          },
        );
        client.dio.httpClientAdapter = adapter;
        final language = FarmLanguageController();
        addTearDown(language.dispose);
        addTearDown(() => client.dio.close(force: true));
        var loggedOut = false;
        var openedListings = false;
        await tester.pumpWidget(
          FarmLanguage(
            controller: language,
            child: MaterialApp(
              locale: farmer ? const Locale('km') : const Locale('en'),
              supportedLocales: const [Locale('km'), Locale('en')],
              localizationsDelegates: GlobalMaterialLocalizations.delegates,
              home: Scaffold(
                body: LiveProfilePage(
                  profiles: ProfileRepository(client),
                  orders: OrderRepository(client),
                  issues: IssueRepository(client),
                  active: true,
                  farmer: farmer,
                  marketplace: farmer ? MarketplaceRepository(client) : null,
                  onListings: farmer ? () => openedListings = true : null,
                  onOrders: () {},
                  onLogout: () => loggedOut = true,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();
        expect(find.text('សុខ ដារ៉ា'), findsOneWidget);
        expect(find.text('3'), findsOneWidget);
        expect(find.text('1'), findsNWidgets(2));
        expect(tester.takeException(), isNull);

        if (farmer) {
          expect(find.text('កំពង់ស្ពឺ'), findsWidgets);
          expect(adapter.requests, contains('GET /listings/mine'));
          await tester.tap(find.widgetWithText(InkWell, '1').first);
          expect(openedListings, isTrue);
        } else {
          expect(adapter.requests, isNot(contains('GET /listings/mine')));
          await tester.tap(find.text('Purchase history'));
          await tester.pumpAndSettle();
          expect(find.textContaining('completed-1'), findsOneWidget);
          expect(find.textContaining('active-1'), findsNothing);
          Navigator.of(tester.element(find.byType(BottomSheet))).pop();
          await tester.pumpAndSettle();
          final changePassword = find.text('Change password');
          await tester.scrollUntilVisible(changePassword, 200);
          await tester.tap(changePassword);
          await tester.pumpAndSettle();
          final fields = find.descendant(
            of: find.byType(AlertDialog),
            matching: find.byType(TextFormField),
          );
          await tester.enterText(fields.at(0), 'current-test-password');
          await tester.enterText(fields.at(1), 'next-test-password');
          await tester.enterText(fields.at(2), 'next-test-password');
          await tester.tap(find.text('Save'));
          await tester.pumpAndSettle();
          expect(adapter.requests, contains('POST /users/me/change-password'));
          expect(find.text('Password changed.'), findsOneWidget);

          final report = find.text('Report issue');
          await tester.scrollUntilVisible(report, 200);
          await tester.tap(report);
          await tester.pumpAndSettle();
          await tester.enterText(
            find.byType(TextFormField),
            'Test support request',
          );
          await tester.tap(find.text('Submit'));
          await tester.pumpAndSettle();
          expect(adapter.requests, contains('POST /reports'));
          expect(adapter.lastRequestData, {
            'reason': 'Test support request',
            'listingId': null,
            'orderId': null,
          });
          ScaffoldMessenger.of(tester.element(find.byType(LiveProfilePage)))
              .clearSnackBars();
          await tester.pumpAndSettle();
          final logout = find.text('Log out');
          await tester.scrollUntilVisible(logout, 300);
          await tester.tap(logout);
          await tester.pumpAndSettle();
          expect(loggedOut, isFalse);
          await tester.tap(
            find.descendant(of: find.byType(AlertDialog), matching: logout),
          );
          await tester.pumpAndSettle();
          expect(loggedOut, isTrue);
        }
        expect(tester.takeException(), isNull);
      },
    );
  }

  testWidgets('Closing a listing from its action sheet requires confirmation', (
    tester,
  ) async {
    final client = ApiClient(
      config: AppConfig.live(baseUrl: 'https://api.example.test/api/v1'),
    );
    final adapter = _MockAdapter(
      responses: {
        '/listings/mine': (
          200,
          '[{"id":"1","title":"Fresh rice","status":"ACTIVE"}]',
        ),
      },
    );
    client.dio.httpClientAdapter = adapter;
    addTearDown(() => client.dio.close(force: true));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LiveListingsPage(marketplace: MarketplaceRepository(client)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Listing actions'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsOneWidget);
    await tester.tap(find.text('Close listing'));
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsOneWidget);
    expect(adapter.requests, ['GET /listings/mine']);
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(adapter.requests, ['GET /listings/mine']);
    await tester.tap(find.byTooltip('Listing actions'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Close listing'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Close listing'));
    await tester.pumpAndSettle();
    expect(adapter.requests, [
      'GET /listings/mine',
      'POST /listings/1/close',
      'GET /listings/mine',
    ]);
  });

  testWidgets('Empty Farmer listings opens the LIVE create form', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 844));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final client = ApiClient(
      config: AppConfig.live(baseUrl: 'https://api.example.test/api/v1'),
    );
    final adapter = _MockAdapter(responses: {'/listings/mine': (200, '[]')});
    client.dio.httpClientAdapter = adapter;
    addTearDown(() => client.dio.close(force: true));
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: LiveListingsPage(marketplace: MarketplaceRepository(client)),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('No listings yet'), findsOneWidget);
    expect(find.text('Add listing'), findsOneWidget);
    await tester.tap(find.text('Add listing'));
    await tester.pumpAndSettle();
    expect(find.text('Create listing'), findsOneWidget);
    expect(adapter.requests, ['GET /listings/mine']);
    await tester.tap(find.text('KHR'));
    await tester.pumpAndSettle();
    expect(find.text('Price (KHR)'), findsOneWidget);
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'Fresh rice');
    await tester.enterText(fields.at(1), '6000');
    await tester.enterText(fields.at(2), '10');
    await tester.pumpAndSettle();
    final publish = find.text('Publish listing');
    await tester.ensureVisible(publish);
    await tester.tap(publish);
    await tester.pumpAndSettle();
    expect(adapter.requests, [
      'GET /listings/mine',
      'POST /listings',
      'GET /listings/mine',
    ]);
  });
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
  testWidgets(
    'LIVE order details distinguish a proposed quantity from confirmed delivery',
    (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 760));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final client = ApiClient(
        config: const AppConfig(
          mode: AppMode.live,
          baseUrl: 'https://api.example.test/api/v1',
        ),
      );
      client.dio.interceptors.clear();
      client.dio.httpClientAdapter = _MockAdapter(
        responses: {
          '/orders': (
            200,
            '[{"id":"order-1","status":"ACCEPTED","currency":"USD","requestedQty":100,"deliveredQty":96}]',
          ),
        },
      );
      addTearDown(() => client.dio.close(force: true));
      await tester.pumpWidget(
        MaterialApp(
          home: LiveOrdersPage(
            orders: OrderRepository(client),
            payments: PaymentRepository(client),
            issues: IssueRepository(client),
            farmer: false,
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('Order order-1'));
      await tester.pumpAndSettle();

      expect(find.text('Order details'), findsOneWidget);
      expect(find.text('Review delivered quantity'), findsOneWidget);
      expect(find.text('96'), findsOneWidget);
      expect(find.text('Final total'), findsNothing);

      await tester.tap(find.text('Confirm delivery'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(TextField, '96'), findsOneWidget);
    },
  );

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
      expect(find.byType(BottomSheet), findsOneWidget);
      await tester.tap(find.text('English'));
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
    expect(find.text('Sign in to your account'), findsOneWidget);
    await tester.tap(find.byTooltip('Language'));
    await tester.pumpAndSettle();
    expect(find.text('ចូលគណនីរបស់អ្នក'), findsOneWidget);
  });

  testWidgets('Registration requires matching passwords and an explicit role', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 1500));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final tokens = TokenStorage();
    final client = ApiClient(
      config: AppConfig.live(baseUrl: 'https://api.example.test/api/v1'),
      tokenStorage: tokens,
    );
    final adapter = _MockAdapter(
      responses: {
        '/auth/register': (
          201,
          '{"role":"FARMER","accessToken":"access","refreshToken":"refresh"}',
        ),
      },
    );
    client.dio.httpClientAdapter = adapter;
    final language = FarmLanguageController();
    language.select(FarmLocale.english);
    addTearDown(language.dispose);
    addTearDown(() => client.dio.close(force: true));
    String? authenticatedRole;
    await tester.pumpWidget(
      FarmLanguage(
        controller: language,
        child: MaterialApp(
          home: LiveLoginPage(
            auth: AuthRepository(client, tokens),
            onAuthenticated: (role) => authenticatedRole = role,
          ),
        ),
      ),
    );
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    final fields = find.byType(TextField);
    final submit = find.text('Create account');
    expect(
      tester.widget<TextField>(fields.first).decoration?.labelText,
      'Full name',
    );
    await tester.enterText(fields.at(1), 'grower@example.test');
    await tester.enterText(fields.at(2), 'example-password');
    await tester.enterText(fields.at(3), 'wrong-password');
    await tester.pumpAndSettle();
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Enter your full name.'), findsOneWidget);
    expect(adapter.requests, isEmpty);
    await tester.enterText(fields.at(0), 'Dara Sok');
    await tester.pumpAndSettle();
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match.'), findsOneWidget);
    expect(adapter.requests, isEmpty);
    await tester.enterText(fields.at(3), 'example-password');
    await tester.pumpAndSettle();
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(find.text('Choose Buyer or Farmer to continue.'), findsOneWidget);
    expect(adapter.requests, isEmpty);
    await tester.ensureVisible(find.text('Farmer'));
    await tester.tap(find.text('Farmer'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(adapter.requests, ['POST /auth/register']);
    expect(adapter.lastRequestData, {
      'email': 'grower@example.test',
      'password': 'example-password',
      'role': 'FARMER',
      'fullName': 'Dara Sok',
    });
    expect(authenticatedRole, 'FARMER');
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
