import 'package:flutter/material.dart';

import '../core/api/api_client.dart';
import '../core/auth/token_storage.dart';
import '../core/config/app_config.dart';
import '../core/demo/demo_store.dart';
import '../data/repositories/auth_repository.dart';
import '../data/repositories/marketplace_repository.dart';
import '../data/repositories/order_repository.dart';
import '../data/repositories/profile_repository.dart';
import '../data/repositories/payment_dashboard_repository.dart';
import '../features/orders/live_orders_page.dart';
import '../features/farmer/live_listings_page.dart';
import '../features/farmer/live_sales_page.dart';
import '../features/profile/live_profile_page.dart';
import '../features/auth/live_login_page.dart';
import '../features/farmer/farmer_pages.dart';
import '../features/marketplace/live_marketplace_page.dart';
import '../features/marketplace/marketplace_page.dart';
import '../features/orders/orders_page.dart';
import '../features/profile/profile_page.dart';

class AgriLinkApp extends StatefulWidget {
  const AgriLinkApp({super.key, this.config = AppConfig.demo});
  final AppConfig config;
  @override
  State<AgriLinkApp> createState() => _AgriLinkAppState();
}

class _AgriLinkAppState extends State<AgriLinkApp> {
  final store = DemoStore();
  final scaffoldKey = GlobalKey<ScaffoldState>();
  int tab = 0;

  @override
  Widget build(BuildContext context) {
    if (!widget.config.isDemo) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'AgriLink Cambodia',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff237a45)),
        ),
        home: _LiveFlow(config: widget.config),
      );
    }
    final farmer = store.activeRole == DemoRole.farmer;
    final labels = farmer
        ? ['ទំព័រដើម', 'ផលិតផល', 'ការលក់', 'គណនី']
        : ['ទីផ្សារ', 'បញ្ជាទិញ', 'គណនី'];
    final pages = farmer
        ? [
            FarmerDashboardPage(store: store),
            MarketplacePage(store: store),
            SalesPage(store: store),
            ProfilePage(store: store),
          ]
        : [
            MarketplacePage(store: store),
            OrdersPage(store: store),
            ProfilePage(store: store),
          ];
    if (tab >= pages.length) tab = 0;

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'AgriLink Cambodia',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xff237a45)),
        scaffoldBackgroundColor: const Color(0xfff8faf7),
      ),
      home: Scaffold(
        key: scaffoldKey,
        appBar: AppBar(
          title: Text(
            labels[tab],
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          actions: const [
            Padding(
              padding: EdgeInsets.only(right: 16),
              child: CircleAvatar(child: Text('អ')),
            ),
          ],
        ),
        body: IndexedStack(index: tab, children: pages),
        bottomNavigationBar: NavigationBar(
          selectedIndex: tab,
          onDestinationSelected: (i) => setState(() => tab = i),
          destinations: labels
              .map(
                (x) => NavigationDestination(
                  icon: const Icon(Icons.circle_outlined),
                  label: x,
                ),
              )
              .toList(),
        ),
        drawer: Drawer(
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const SizedBox(height: 30),
              const Text(
                'AgriLink Cambodia',
                style: TextStyle(
                  fontSize: 22,
                  fontWeight: FontWeight.w900,
                  color: Color(0xff154734),
                ),
              ),
              const Text('ភ្ជាប់កសិករ • ពង្រឹងសហគមន៍'),
              const Divider(height: 35),
              SegmentedButton<DemoRole>(
                segments: const [
                  ButtonSegment(value: DemoRole.buyer, label: Text('អ្នកទិញ')),
                  ButtonSegment(value: DemoRole.farmer, label: Text('កសិករ')),
                ],
                selected: {store.activeRole},
                onSelectionChanged: (v) {
                  store.switchRole(v.first);
                  setState(() => tab = 0);
                  scaffoldKey.currentState?.closeDrawer();
                },
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const Icon(Icons.restart_alt),
                title: const Text('កំណត់ DEMO ឡើងវិញ'),
                onTap: () {
                  store.reset();
                  scaffoldKey.currentState?.closeDrawer();
                },
              ),
              Container(
                padding: const EdgeInsets.all(12),
                color: const Color(0xfffff8e1),
                child: const Text('DEMO MODE • ទិន្នន័យសាកល្បង'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LiveFlow extends StatefulWidget {
  const _LiveFlow({required this.config});
  final AppConfig config;
  @override
  State<_LiveFlow> createState() => _LiveFlowState();
}

class _LiveFlowState extends State<_LiveFlow> {
  late final TokenStorage _tokens = TokenStorage();
  late final ApiClient client = ApiClient(
    config: widget.config,
    tokenStorage: _tokens,
  );
  late final AuthRepository auth = AuthRepository(client, _tokens);
  late final MarketplaceRepository marketplace = MarketplaceRepository(client);
  late final OrderRepository orders = OrderRepository(client);
  late final ProfileRepository profiles = ProfileRepository(client);
  late final PaymentRepository payments = PaymentRepository(client);
  late final DashboardRepository dashboard = DashboardRepository(client);
  late final IssueRepository issues = IssueRepository(client);
  String? role;
  int tab = 0;

  @override
  Widget build(BuildContext context) => role == null
      ? LiveLoginPage(
          auth: auth,
          onAuthenticated: (value) => setState(() { role = value; tab = 0; }),
        )
      : _shell();

  Widget _shell() {
    final isFarmer = role!.toUpperCase() == 'FARMER';
    final pages = isFarmer
        ? [LiveSalesPage(dashboard: dashboard), LiveListingsPage(marketplace: marketplace), LiveOrdersPage(orders: orders, payments: payments, issues: issues, farmer: true), LiveProfilePage(profiles: profiles, farmer: true)]
        : [LiveMarketplacePage(marketplace: marketplace, orders: orders), LiveOrdersPage(orders: orders, payments: payments, issues: issues, farmer: false), LiveProfilePage(profiles: profiles, farmer: false)];
    final labels = isFarmer ? ['Sales', 'Listings', 'Orders', 'Profile'] : ['Market', 'Orders', 'Profile'];
    if (tab >= pages.length) tab = 0;
    return Scaffold(
      appBar: AppBar(title: Text('AgriLink • ${isFarmer ? 'Farmer' : 'Buyer'}'), actions: [IconButton(tooltip: 'Log out', onPressed: () async { await _tokens.clear(); if (mounted) setState(() { role = null; tab = 0; }); }, icon: const Icon(Icons.logout))]),
      body: IndexedStack(index: tab, children: pages),
      bottomNavigationBar: NavigationBar(selectedIndex: tab, onDestinationSelected: (i) => setState(() => tab = i), destinations: [for (var i = 0; i < labels.length; i++) NavigationDestination(icon: Icon([Icons.storefront, Icons.receipt_long, Icons.person, Icons.inventory_2][i]), label: labels[i])]),
    );
  }
}
