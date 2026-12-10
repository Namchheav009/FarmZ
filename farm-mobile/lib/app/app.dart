import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '../core/l10n/farm_language.dart';
import '../core/api/api_client.dart';
import '../shared/widgets/farmz_brand.dart';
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

class FarmZApp extends StatefulWidget {
  const FarmZApp({super.key, this.config = AppConfig.demo});
  final AppConfig config;
  @override
  State<FarmZApp> createState() => _FarmZAppState();
}

class _FarmZAppState extends State<FarmZApp> {
  final store = DemoStore();
  final scaffoldKey = GlobalKey<ScaffoldState>();
  int tab = 0;

  final language = FarmLanguageController();

  @override
  void initState() {
    super.initState();
    language.load();
  }

  @override
  void dispose() {
    language.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: language,
    builder: (context, _) => FarmLanguage(
      controller: language,
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: FarmZBrand.name,
        theme: farmZTheme(),
        locale: language.locale,
        supportedLocales: const [Locale('km'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Builder(
          builder: (context) {
            if (widget.config.isDemo) return _demo(context);
            if (widget.config.baseUrl.isNotEmpty) {
              return _LiveFlow(config: widget.config);
            }
            return Scaffold(
              appBar: AppBar(actions: const [FarmLanguageMenu()]),
              body: Center(
                child: Text(
                  context.tr('FarmZ LIVE requires MOBILE_API_BASE_URL.'),
                ),
              ),
            );
          },
        ),
      ),
    ),
  );

  Widget _demo(BuildContext context) {
    final farmer = store.activeRole == DemoRole.farmer;
    final labels =
        (farmer
                ? ['Home', 'Products', 'Orders', 'Sales', 'Profile']
                : ['Market', 'Orders', 'Profile'])
            .map(context.tr)
            .toList();
    final pages = farmer
        ? [
            FarmerDashboardPage(
              store: store,
              onListings: () => setState(() => tab = 1),
              onOrders: () => setState(() => tab = 2),
            ),
            MarketplacePage(store: store),
            OrdersPage(store: store),
            SalesPage(store: store),
            ProfilePage(store: store),
          ]
        : [
            MarketplacePage(store: store),
            OrdersPage(store: store),
            ProfilePage(store: store),
          ];
    final icons = farmer
        ? [
            CupertinoIcons.house,
            CupertinoIcons.cube_box,
            CupertinoIcons.doc_text,
            CupertinoIcons.chart_bar,
            CupertinoIcons.person_crop_circle,
          ]
        : [
            CupertinoIcons.bag,
            CupertinoIcons.doc_text,
            CupertinoIcons.person_crop_circle,
          ];
    if (tab >= pages.length) tab = 0;

    return Scaffold(
      key: scaffoldKey,
      appBar: AppBar(
        title: Text(
          labels[tab],
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: const [FarmLanguageMenu()],
      ),
      body: _FarmContent(
        child: IndexedStack(index: tab, children: pages),
      ),
      bottomNavigationBar: _FarmTabBar(
        currentIndex: tab,
        onTap: (index) => setState(() => tab = index),
        labels: labels,
        icons: icons,
      ),
      drawer: Drawer(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            const SizedBox(height: 30),
            const FarmZBrand(),
            Text(
              context.tr(FarmZBrand.description),
              textAlign: TextAlign.center,
            ),
            Text(
              context.tr('Connecting farmers and strengthening communities'),
            ),
            const Divider(height: 35),
            SegmentedButton<DemoRole>(
              segments: [
                ButtonSegment(
                  value: DemoRole.buyer,
                  label: Text(context.tr('Buyer')),
                ),
                ButtonSegment(
                  value: DemoRole.farmer,
                  label: Text(context.tr('Farmer')),
                ),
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
              title: Text(context.tr('Reset DEMO')),
              onTap: () {
                store.reset();
                scaffoldKey.currentState?.closeDrawer();
              },
            ),
            Container(
              padding: const EdgeInsets.all(12),
              color: const Color(0xfffff8e1),
              child: Text(context.tr('DEMO MODE • Sample data')),
            ),
          ],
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
          onAuthenticated: (value) => setState(() {
            role = value;
            tab = 0;
          }),
        )
      : _shell();

  Widget _shell() {
    final isFarmer = role!.toUpperCase() == 'FARMER';
    final pages = isFarmer
        ? [
            LiveSalesPage(
              dashboard: dashboard,
              marketplace: marketplace,
              orders: orders,
              active: tab == 0,
              onListings: () => setState(() => tab = 1),
              onOrders: () => setState(() => tab = 2),
            ),
            LiveListingsPage(marketplace: marketplace),
            LiveOrdersPage(
              orders: orders,
              payments: payments,
              issues: issues,
              farmer: true,
            ),
            LiveProfilePage(profiles: profiles, farmer: true),
          ]
        : [
            LiveMarketplacePage(marketplace: marketplace, orders: orders),
            LiveOrdersPage(
              orders: orders,
              payments: payments,
              issues: issues,
              farmer: false,
            ),
            LiveProfilePage(profiles: profiles, farmer: false),
          ];
    final labels =
        (isFarmer
                ? ['Home', 'Listings', 'Orders', 'Profile']
                : ['Market', 'Orders', 'Profile'])
            .map(context.tr)
            .toList();
    final icons = isFarmer
        ? [
            CupertinoIcons.house,
            CupertinoIcons.cube_box,
            CupertinoIcons.doc_text,
            CupertinoIcons.person_crop_circle,
          ]
        : [
            CupertinoIcons.bag,
            CupertinoIcons.doc_text,
            CupertinoIcons.person_crop_circle,
          ];
    if (tab >= pages.length) tab = 0;
    return Scaffold(
      appBar: AppBar(
        title: Text('FarmZ • ${context.tr(isFarmer ? 'Farmer' : 'Buyer')}'),
        actions: [
          const FarmLanguageMenu(),
          IconButton(
            tooltip: context.tr('Log out'),
            onPressed: () async {
              await auth.logout();
              if (mounted) {
                setState(() {
                  role = null;
                  tab = 0;
                });
              }
            },
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      body: _FarmContent(
        child: IndexedStack(index: tab, children: pages),
      ),
      bottomNavigationBar: _FarmTabBar(
        currentIndex: tab,
        onTap: (index) => setState(() => tab = index),
        labels: labels,
        icons: icons,
      ),
    );
  }
}

class _FarmContent extends StatelessWidget {
  const _FarmContent({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 880),
      child: SizedBox.expand(child: child),
    ),
  );
}

class _FarmTabBar extends StatelessWidget {
  const _FarmTabBar({
    required this.currentIndex,
    required this.onTap,
    required this.labels,
    required this.icons,
  });

  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<String> labels;
  final List<IconData> icons;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return CupertinoTheme(
      data: CupertinoThemeData(
        primaryColor: theme.colorScheme.primary,
        textTheme: const CupertinoTextThemeData(
          tabLabelTextStyle: TextStyle(
            fontFamily: 'Inter',
            fontFamilyFallback: ['Noto Sans Khmer'],
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      child: CupertinoTabBar(
        height: 58,
        backgroundColor: theme.colorScheme.surface,
        inactiveColor: theme.colorScheme.onSurfaceVariant,
        currentIndex: currentIndex,
        onTap: onTap,
        items: [
          for (var i = 0; i < labels.length; i++)
            BottomNavigationBarItem(
              icon: Icon(icons[i]),
              activeIcon: DecoratedBox(
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 3,
                  ),
                  child: Icon(icons[i]),
                ),
              ),
              label: labels[i],
            ),
        ],
      ),
    );
  }
}
