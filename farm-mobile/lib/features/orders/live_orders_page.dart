import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../core/l10n/farm_language.dart';
import '../../data/repositories/order_repository.dart';
import '../../data/repositories/payment_dashboard_repository.dart';
import '../../shared/widgets/farmz_brand.dart';

class LiveOrdersPage extends StatefulWidget {
  const LiveOrdersPage({
    super.key,
    required this.orders,
    required this.payments,
    required this.issues,
    required this.farmer,
    this.active = true,
    this.onAcceptedCount,
  });
  final OrderRepository orders;
  final PaymentRepository payments;
  final IssueRepository issues;
  final bool farmer;
  final bool active;
  final ValueChanged<int>? onAcceptedCount;
  @override
  State<LiveOrdersPage> createState() => _LiveOrdersPageState();
}

class _LiveOrdersPageState extends State<LiveOrdersPage> {
  bool loading = true;
  String? error;
  List<Map<String, dynamic>> rows = [];
  @override
  void initState() {
    super.initState();
    load();
  }

  @override
  void didUpdateWidget(covariant LiveOrdersPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active && !loading) load();
  }

  Future<void> load() async {
    if (!mounted) return;
    setState(() {
      loading = true;
      error = null;
    });
    try {
      final data = (await widget.orders.list()).data;
      final list = data is List
          ? data
          : data is Map
          ? (data['content'] ?? data['items'] ?? data['data'] ?? [])
          : [];
      if (list is! List) throw const FormatException();
      if (mounted) {
        setState(
          () => rows = list
              .whereType<Map>()
              .map((e) => Map<String, dynamic>.from(e))
              .toList(),
        );
        widget.onAcceptedCount?.call(
          rows.where((order) => status(order) == 'ACCEPTED').length,
        );
      }
    } catch (_) {
      if (mounted) setState(() => error = 'Could not load orders.');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  String value(Map x, List<String> keys, [String fallback = '—']) =>
      (keys
              .map((k) => x[k])
              .firstWhere((v) => v != null, orElse: () => fallback))
          .toString();
  String id(Map x) => value(x, ['id', 'orderId'], '');
  String status(Map x) => value(x, ['status', 'orderStatus'], '').toUpperCase();

  @override
  Widget build(BuildContext context) {
    Widget body;
    if (loading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (error != null) {
      body = Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(context.tr(error!)),
            TextButton(onPressed: load, child: Text(context.tr('Retry'))),
          ],
        ),
      );
    } else if (rows.isEmpty) {
      body = Center(child: Text(context.tr('No orders yet.')));
    } else {
      body = RefreshIndicator(
        onRefresh: load,
        child: ListView.separated(
          padding: const EdgeInsets.all(16),
          physics: const AlwaysScrollableScrollPhysics(),
          itemCount: rows.length,
          itemBuilder: (_, index) => _orderCard(rows[index]),
          separatorBuilder: (_, _) => const SizedBox(height: 12),
        ),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.farmer
              ? context.tr('Incoming orders • LIVE')
              : context.tr('My orders • LIVE'),
        ),
        actions: [
          IconButton(
            tooltip: context.tr('Refresh'),
            onPressed: load,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: body,
    );
  }

  Widget _orderCard(Map<String, dynamic> o) {
    final item = o['item'] is Map
        ? Map<String, dynamic>.from(o['item'] as Map)
        : <String, dynamic>{};
    final requested = item['requestedQty'] ?? o['requestedQty'];
    final delivered = item['deliveredQty'] ?? o['deliveredQty'];
    final total = o['finalTotal'] ?? '—';
    final paymentStatus = o['paymentStatus'];
    return Card(
      child: ListTile(
        leading: const Icon(Icons.receipt_long_outlined),
        title: Text(context.tr('Order {id}', {'id': id(o)})),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 4),
            FarmZStatusLabel(context.statusLabel(status(o))),
            const SizedBox(height: 4),
            Text(
              context.tr('Requested: {quantity}', {
                'quantity': requested ?? '—',
              }),
            ),
            if (delivered != null && status(o) != 'ACCEPTED')
              Text(
                context.tr('Delivered: {quantity}', {'quantity': delivered}),
              ),
            if (o['finalTotal'] != null)
              Text('$total ${value(o, ['currency'], '')}'.trim()),
            if (paymentStatus != null)
              Text(
                context.tr('TEST payment: {status}', {
                  'status': context.statusLabel('$paymentStatus'),
                }),
              ),
          ],
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _showOrder(o),
      ),
    );
  }

  void _showOrder(Map<String, dynamic> order) {
    final orderId = id(order);
    var busy = false;
    Navigator.of(context).push<void>(
      MaterialPageRoute(
        builder: (_) => StatefulBuilder(
          builder: (detailContext, setDetailState) {
            final theme = Theme.of(detailContext);
            final currentStatus = status(order);
            final paymentStatus = order['paymentStatus'];
            final item = order['item'] is Map ? order['item'] as Map : order;
            final requested = item['requestedQty'] ?? order['requestedQty'];
            final delivered = item['deliveredQty'] ?? order['deliveredQty'];
            final total = order['finalTotal'];
            final currency = value(order, ['currency'], '');
            final accepted = currentStatus == 'ACCEPTED';
            final deliveryComplete = [
              'DELIVERED',
              'AWAITING_PAYMENT',
              'COMPLETED',
            ].contains(currentStatus);
            final verified =
                paymentStatus == 'VERIFIED' || currentStatus == 'COMPLETED';

            Future<void> run(Future<void> Function() action) async {
              setDetailState(() => busy = true);
              try {
                await action();
              } finally {
                if (detailContext.mounted) {
                  setDetailState(() {
                    busy = false;
                    for (final row in rows) {
                      if (id(row) == orderId) {
                        order = row;
                        break;
                      }
                    }
                  });
                }
              }
            }

            return Scaffold(
              appBar: AppBar(
                centerTitle: false,
                title: Text(detailContext.tr('Order details')),
                actions: [
                  Padding(
                    padding: const EdgeInsetsDirectional.only(end: 16),
                    child: FarmZStatusLabel(
                      detailContext.statusLabel(currentStatus),
                    ),
                  ),
                ],
              ),
              body: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 580),
                  child: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      SelectableText(orderId, style: theme.textTheme.bodySmall),
                      const SizedBox(height: 16),
                      if (accepted)
                        FarmZCover(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Text(
                                detailContext.tr('Review delivered quantity'),
                              ),
                              Text(
                                '${delivered ?? requested ?? '—'}',
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 12),
                              FilledButton(
                                style: FilledButton.styleFrom(
                                  backgroundColor: Colors.white,
                                  foregroundColor: FarmZCover.background,
                                ),
                                onPressed: busy
                                    ? null
                                    : () =>
                                          run(() => _delivery(orderId, order)),
                                child: Text(
                                  detailContext.tr('Confirm delivery'),
                                ),
                              ),
                            ],
                          ),
                        ),
                      const SizedBox(height: 20),
                      Text(
                        detailContext.tr('Amount'),
                        style: theme.textTheme.titleMedium,
                      ),
                      for (final (label, amount) in [
                        ('Requested quantity', requested),
                        if (deliveryComplete) ('Delivered quantity', delivered),
                        if (total != null)
                          ('Final total', '$total $currency'.trim()),
                      ]) ...[
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(detailContext.tr(label)),
                          trailing: Text('${amount ?? '—'}'),
                        ),
                        const Divider(height: 1),
                      ],
                      const SizedBox(height: 22),
                      Text(
                        detailContext.tr('Progress'),
                        style: theme.textTheme.titleMedium,
                      ),
                      for (final (label, done) in [
                        ('Requested', true),
                        if (![
                          'CANCELLED',
                          'DECLINED',
                        ].contains(currentStatus)) ...[
                          ('Accepted', accepted || deliveryComplete),
                          (
                            'Delivery confirmed by both parties',
                            deliveryComplete,
                          ),
                          ('TEST payment verified', verified),
                          ('Completed', currentStatus == 'COMPLETED'),
                        ] else
                          (detailContext.statusLabel(currentStatus), true),
                      ])
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          dense: true,
                          leading: Icon(
                            done
                                ? Icons.check_circle
                                : Icons.radio_button_unchecked,
                            color: done
                                ? theme.colorScheme.primary
                                : theme.colorScheme.outline,
                          ),
                          title: Text(detailContext.tr(label)),
                        ),
                      if (paymentStatus != null)
                        Text(
                          detailContext.tr('TEST payment: {status}', {
                            'status': detailContext.statusLabel(
                              '$paymentStatus',
                            ),
                          }),
                        ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        children: [
                          if (widget.farmer &&
                              currentStatus == 'REQUESTED') ...[
                            FilledButton(
                              onPressed: busy
                                  ? null
                                  : () => run(
                                      () => act(
                                        () => widget.orders.accept(orderId),
                                      ),
                                    ),
                              child: Text(detailContext.tr('Accept')),
                            ),
                            TextButton(
                              onPressed: busy
                                  ? null
                                  : () => run(
                                      () => act(
                                        () => widget.orders.decline(orderId),
                                      ),
                                    ),
                              child: Text(detailContext.tr('Decline')),
                            ),
                          ],
                          if (!widget.farmer &&
                              (currentStatus == 'REQUESTED' || accepted))
                            TextButton(
                              onPressed: busy
                                  ? null
                                  : () => run(() => _cancel(orderId)),
                              child: Text(detailContext.tr('Cancel')),
                            ),
                          if (!widget.farmer &&
                              currentStatus == 'AWAITING_PAYMENT' &&
                              (paymentStatus == null ||
                                  paymentStatus == 'PENDING'))
                            FilledButton(
                              onPressed: busy
                                  ? null
                                  : () => run(() => _payment(orderId)),
                              child: Text(
                                detailContext.tr('TEST payment instructions'),
                              ),
                            ),
                          TextButton.icon(
                            onPressed: busy ? null : () => _history(orderId),
                            icon: const Icon(Icons.history),
                            label: Text(detailContext.tr('History')),
                          ),
                          TextButton.icon(
                            onPressed: busy
                                ? null
                                : () => run(() => _report(orderId)),
                            icon: const Icon(Icons.flag_outlined),
                            label: Text(detailContext.tr('Report issue')),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Future<void> act(Future<dynamic> Function() action) async {
    try {
      await action();
      await load();
    } on DioException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              context.tr('Action failed ({reason}).', {
                'reason': e.response?.statusCode ?? context.tr('network error'),
              }),
            ),
          ),
        );
      }
    }
  }

  Future<void> _cancel(String order) async {
    final reason = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(context.tr('Cancel order')),
        content: TextField(
          controller: reason,
          decoration: InputDecoration(
            labelText: context.tr('Reason (optional)'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(context.tr('Back')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(context.tr('Cancel order')),
          ),
        ],
      ),
    );
    if (ok == true) {
      await act(() => widget.orders.cancel(order, reason: reason.text));
    }
    reason.dispose();
  }

  Future<void> _delivery(String order, Map o) async {
    final item = o['item'] is Map
        ? Map<String, dynamic>.from(o['item'] as Map)
        : <String, dynamic>{};
    final initial =
        item['deliveredQty'] ??
        o['deliveredQty'] ??
        item['requestedQty'] ??
        o['requestedQty'] ??
        1;
    final qty = TextEditingController(text: '$initial');
    final v = await showDialog<double>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(context.tr('Confirm delivery')),
        content: TextField(
          controller: qty,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: context.tr('Delivered quantity'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(context.tr('Back')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, double.tryParse(qty.text)),
            child: Text(context.tr('Confirm')),
          ),
        ],
      ),
    );
    qty.dispose();
    if (v != null) {
      await act(() => widget.orders.confirmDelivery(order, v, true));
    }
  }

  Future<void> _payment(String order) async {
    try {
      final r = await widget.payments.instructions(order);
      if (!mounted) return;
      final payload = r.data;
      if (payload is! Map || payload['testOnly'] != true) {
        throw const FormatException('Expected TEST payment instructions');
      }
      final currency = payload['currency'];
      final reference = payload['reference'];
      final amount = double.tryParse('${payload['amount']}');
      if (currency is! String ||
          currency.trim().isEmpty ||
          reference is! String ||
          reference.trim().isEmpty ||
          amount == null ||
          !amount.isFinite ||
          amount <= 0) {
        throw const FormatException('Incomplete TEST payment instructions');
      }
      await showDialog<void>(
        context: context,
        builder: (c) => AlertDialog(
          title: Text(context.tr('TEST payment instructions')),
          content: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              mainAxisSize: MainAxisSize.min,
              children: [
                FarmZCover(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(context.tr('TEST ONLY — simulated KHQR')),
                      const SizedBox(height: 8),
                      Text(
                        context.tr('Final amount: {amount}', {
                          'amount': "${payload['amount']} $currency",
                        }),
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                SelectableText(
                  context.tr('Reference: {reference}', {
                    'reference': reference,
                  }),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(c),
              child: Text(context.tr('Close')),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(c);
                if (mounted) {
                  _paymentReport(order, reference, amount, currency);
                }
              },
              child: Text(context.tr('Report TEST payment')),
            ),
          ],
        ),
      );
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(context.tr('Could not load payment instructions.')),
          ),
        );
      }
    }
  }

  Future<void> _paymentReport(
    String order,
    String reference,
    double amount,
    String currency,
  ) async {
    var reportedReference = reference;
    var reportedAmount = amount.toString();
    final result = await showDialog<(String, double)?>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(context.tr('Report TEST payment')),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextFormField(
              initialValue: reference,
              onChanged: (value) => reportedReference = value,
              decoration: InputDecoration(labelText: context.tr('Reference')),
            ),
            TextFormField(
              initialValue: reportedAmount,
              onChanged: (value) => reportedAmount = value,
              keyboardType: const TextInputType.numberWithOptions(
                decimal: true,
              ),
              decoration: InputDecoration(
                labelText: context.tr('Amount'),
                suffixText: currency,
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c),
            child: Text(context.tr('Back')),
          ),
          FilledButton(
            onPressed: () {
              final n = double.tryParse(reportedAmount.trim());
              final ref = reportedReference.trim();
              if (n != null && n.isFinite && n > 0 && ref.isNotEmpty) {
                Navigator.pop(c, (ref, n));
              }
            },
            child: Text(context.tr('Submit')),
          ),
        ],
      ),
    );
    if (result != null && mounted) {
      await act(
        () => widget.payments.report(order, result.$1, result.$2, currency),
      );
    }
  }

  Future<void> _history(String order) async {
    try {
      final response = await widget.orders.history(order);
      final entries = response.data;
      if (entries is! List) throw const FormatException();
      if (mounted) {
        showDialog<void>(
          context: context,
          builder: (c) => AlertDialog(
            title: Text(context.tr('Order history')),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (entries.isEmpty) Text(c.tr('No order history yet.')),
                  for (final entry in entries.whereType<Map>())
                    Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Text(
                        [
                          [
                            if (entry['previousStatus']
                                case final String previous)
                              c.statusLabel(previous),
                            c.statusLabel('${entry['status'] ?? ''}'),
                          ].join(' → '),
                          if (DateTime.tryParse('${entry['changedAt']}')
                              case final DateTime date)
                            MaterialLocalizations.of(c)
                                .formatMediumDate(date.toLocal()),
                          if (entry['changedBy'] case final String actor) actor,
                          if (entry['reason'] case final String reason) reason,
                        ].join('\n'),
                      ),
                    ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(c),
                child: Text(context.tr('Close')),
              ),
            ],
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.tr('Could not load order history.'))),
        );
      }
    }
  }

  Future<void> _report(String order) async {
    final reason = TextEditingController();
    final submitted = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(context.tr('Report an issue')),
        content: TextField(
          controller: reason,
          maxLines: 3,
          decoration: InputDecoration(
            labelText: context.tr('Describe the issue'),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: Text(context.tr('Back')),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: Text(context.tr('Send report')),
          ),
        ],
      ),
    );
    if (submitted == true && reason.text.trim().isNotEmpty) {
      await act(() => widget.issues.create(reason.text.trim(), orderId: order));
    }
    reason.dispose();
  }
}
