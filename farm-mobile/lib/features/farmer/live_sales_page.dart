import 'package:flutter/material.dart';
import '../../data/repositories/payment_dashboard_repository.dart';

class LiveSalesPage extends StatefulWidget {
  const LiveSalesPage({super.key, required this.dashboard});
  final DashboardRepository dashboard;
  @override
  State<LiveSalesPage> createState() => _LiveSalesPageState();
}

class _LiveSalesPageState extends State<LiveSalesPage> {
  bool busy = true;
  String? error;
  dynamic data;
  @override
  void initState() { super.initState(); load(); }
  Future<void> load() async {
    setState(() { busy = true; error = null; });
    try { data = (await widget.dashboard.farmerSales()).data; }
    catch (_) { error = 'Could not load sales summary.'; }
    finally { if (mounted) setState(() => busy = false); }
  }
  @override
  Widget build(BuildContext context) {
    if (busy) return const Scaffold(body: Center(child: CircularProgressIndicator()));
    if (error != null) return Scaffold(body: Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(error!), TextButton(onPressed: load, child: const Text('Retry'))])));
    return Scaffold(appBar: AppBar(title: const Text('Sales • LIVE')), body: RefreshIndicator(onRefresh: load, child: ListView(padding: const EdgeInsets.all(16), children: [Text(data.toString()), const SizedBox(height: 12), const Text('Figures are provided by the configured sales endpoint.')])));
  }
}
