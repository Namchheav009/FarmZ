import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../data/repositories/order_repository.dart';
import '../../data/repositories/payment_dashboard_repository.dart';

class LiveOrdersPage extends StatefulWidget {
  const LiveOrdersPage({super.key, required this.orders, required this.payments, required this.issues, required this.farmer});
  final OrderRepository orders;
  final PaymentRepository payments;
  final IssueRepository issues;
  final bool farmer;
  @override
  State<LiveOrdersPage> createState() => _LiveOrdersPageState();
}

class _LiveOrdersPageState extends State<LiveOrdersPage> {
  bool loading = true;
  String? error;
  List<Map<String, dynamic>> rows = [];
  @override
  void initState() { super.initState(); load(); }
  Future<void> load() async {
    setState(() { loading = true; error = null; });
    try { final data = (await widget.orders.list()).data; final list = data is List ? data : data is Map ? (data['content'] ?? data['items'] ?? data['data'] ?? []) : []; if (list is! List) throw const FormatException(); if (mounted) setState(() => rows = list.whereType<Map>().map((e) => Map<String, dynamic>.from(e)).toList()); }
    catch (_) { if (mounted) setState(() => error = 'Could not load orders.'); }
    finally { if (mounted) setState(() => loading = false); }
  }
  String value(Map x, List<String> keys, [String fallback = '—']) => (keys.map((k) => x[k]).firstWhere((v) => v != null, orElse: () => fallback)).toString();
  String id(Map x) => value(x, ['id', 'orderId'], '');
  String status(Map x) => value(x, ['status', 'orderStatus'], '').toUpperCase();

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (error != null) {
      body = Center(child: Column(mainAxisSize: MainAxisSize.min, children: [Text(error!), TextButton(onPressed: load, child: const Text('Retry'))]));
    } else if (rows.isEmpty) {
      body = const Center(child: Text('No orders yet.'));
    } else {
      body = RefreshIndicator(onRefresh: load, child: ListView(children: rows.map(_orderCard).toList()));
    }
    return Scaffold(appBar: AppBar(title: Text(widget.farmer ? 'Incoming orders • LIVE' : 'My orders • LIVE'), actions: [IconButton(onPressed: load, icon: const Icon(Icons.refresh))]), body: body);
  }

  Widget _orderCard(Map<String, dynamic> o) { final item = o['item'] is Map ? Map<String, dynamic>.from(o['item'] as Map) : <String, dynamic>{}; final requested = item['requestedQty'] ?? o['requestedQty']; final delivered = item['deliveredQty'] ?? o['deliveredQty']; final total = o['finalTotal']; return Card(margin: const EdgeInsets.all(10), child: ExpansionTile(title: Text('Order ${id(o)}'), subtitle: Text('${status(o)} • requested $requested • delivered ${delivered ?? '—'} • $total ${value(o, ['currency'], '')}'), children: [Wrap(spacing: 8, children: [if (widget.farmer && status(o) == 'REQUESTED') TextButton(onPressed: () => act(() => widget.orders.accept(id(o))), child: const Text('Accept')), if (widget.farmer && status(o) == 'REQUESTED') TextButton(onPressed: () => act(() => widget.orders.decline(id(o))), child: const Text('Decline')), if (!widget.farmer && ['REQUESTED', 'ACCEPTED'].contains(status(o))) TextButton(onPressed: () => _cancel(id(o)), child: const Text('Cancel')), if (status(o) == 'ACCEPTED') TextButton(onPressed: () => _delivery(id(o), o), child: const Text('Confirm delivery')), if (!widget.farmer && ['ACCEPTED', 'DELIVERED'].contains(status(o))) TextButton(onPressed: () => _payment(id(o)), child: const Text('Payment instructions')), TextButton(onPressed: () => _history(id(o)), child: const Text('History')), TextButton(onPressed: () => _report(id(o)), child: const Text('Report issue'))])]); }
  Future<void> act(Future<dynamic> Function() action) async { try { await action(); await load(); } on DioException catch (e) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Action failed (${e.response?.statusCode ?? 'network error'}).'))); } }
  Future<void> _cancel(String order) async { final reason = TextEditingController(); final ok = await showDialog<bool>(context: context, builder: (c) => AlertDialog(title: const Text('Cancel order'), content: TextField(controller: reason, decoration: const InputDecoration(labelText: 'Reason (optional)')), actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Back')), FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Cancel order'))])); if (ok == true) await act(() => widget.orders.cancel(order, reason: reason.text)); reason.dispose(); }
  Future<void> _delivery(String order, Map o) async { final item = o['item'] is Map ? Map<String, dynamic>.from(o['item'] as Map) : <String, dynamic>{}; final initial = item['requestedQty'] ?? o['requestedQty'] ?? 1; final qty = TextEditingController(text: '$initial'); final v = await showDialog<double>(context: context, builder: (c) => AlertDialog(title: const Text('Confirm delivery'), content: TextField(controller: qty, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Delivered quantity')), actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Back')), FilledButton(onPressed: () => Navigator.pop(c, double.tryParse(qty.text)), child: const Text('Confirm'))])); qty.dispose(); if (v != null) await act(() => widget.orders.confirmDelivery(order, v, true)); }
  Future<void> _payment(String order) async { try { final r = await widget.payments.instructions(order); if (!mounted) return; final payload = r.data; await showDialog<void>(context: context, builder: (c) => AlertDialog(title: const Text('Payment instructions'), content: SingleChildScrollView(child: Text(payload.toString())), actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Close')), FilledButton(onPressed: () { Navigator.pop(c); _paymentReport(order, payload); }, child: const Text('Report payment'))])); } catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not load payment instructions.'))); } }
  Future<void> _paymentReport(String order, dynamic info) async { final ref = TextEditingController(); final currency = info is Map ? '${info['currency'] ?? 'USD'}' : 'USD'; final amt = TextEditingController(text: info is Map ? '${info['amount'] ?? ''}' : ''); final result = await showDialog<(String, double)?>(context: context, builder: (c) => AlertDialog(title: const Text('Report payment'), content: Column(mainAxisSize: MainAxisSize.min, children: [TextField(controller: ref, decoration: const InputDecoration(labelText: 'Reference')), TextField(controller: amt, keyboardType: const TextInputType.numberWithOptions(decimal: true), decoration: const InputDecoration(labelText: 'Amount'))]), actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Back')), FilledButton(onPressed: () { final n = double.tryParse(amt.text); if (n != null) Navigator.pop(c, (ref.text, n)); }, child: const Text('Submit'))])); if (result != null) await act(() => widget.payments.report(order, result.$1, result.$2, currency)); ref.dispose(); amt.dispose(); }
  Future<void> _history(String order) async { try { final response = await widget.orders.history(order); if (mounted) showDialog<void>(context: context, builder: (c) => AlertDialog(title: const Text('Order history'), content: SingleChildScrollView(child: Text(response.data.toString())), actions: [TextButton(onPressed: () => Navigator.pop(c), child: const Text('Close'))])); } catch (_) { if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Could not load order history.'))); } }
  Future<void> _report(String order) async { final reason = TextEditingController(); final submitted = await showDialog<bool>(context: context, builder: (c) => AlertDialog(title: const Text('Report an issue'), content: TextField(controller: reason, maxLines: 3, decoration: const InputDecoration(labelText: 'Describe the issue')), actions: [TextButton(onPressed: () => Navigator.pop(c, false), child: const Text('Back')), FilledButton(onPressed: () => Navigator.pop(c, true), child: const Text('Send report'))])); if (submitted == true && reason.text.trim().isNotEmpty) await act(() => widget.issues.create(reason.text.trim(), orderId: order)); reason.dispose(); }
}
