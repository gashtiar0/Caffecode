import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../api.dart';
import '../models.dart';
import '../widgets.dart';
import 'analytics_screen.dart';
import 'menu_management_screen.dart';
import 'tables_screen.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> with WidgetsBindingObserver {
  static const _pollEvery = Duration(seconds: 5);

  final AudioPlayer _player = AudioPlayer();
  final Set<int> _busy = {};
  Timer? _timer;
  bool _loading = false;
  bool _offline = false;
  bool _showCompleted = false;
  int? _lastSeenId;
  List<CafeOrder>? _pending;
  List<CafeOrder>? _completed;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _refresh();
    // هەر 5 چرکە جارێک داواکاری نوێ دەهێنێت، بەبێ دەستنان بە دوگمەی نوێکردنەوە
    _timer = Timer.periodic(_pollEvery, (_) => _refresh());
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    _player.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) _refresh();
  }

  Future<void> _refresh() async {
    if (_loading) return;
    _loading = true;
    try {
      final pending = await Api.instance.orders('pending');
      final completed = _showCompleted ? await Api.instance.orders('completed') : _completed;
      if (!mounted) return;

      final newestId = pending.fold<int>(0, (max, o) => o.id > max ? o.id : max);
      final hasNew = _lastSeenId != null && newestId > _lastSeenId!;
      if (_lastSeenId == null || hasNew) _lastSeenId = newestId;

      setState(() {
        _pending = pending;
        _completed = completed;
        _offline = false;
      });
      if (hasNew) _alertNewOrder(pending.last.tableNumber);
    } catch (e) {
      debugPrint('Refresh failed: $e');
      if (mounted) setState(() => _offline = true);
    } finally {
      _loading = false;
    }
  }

  Future<void> _alertNewOrder(String table) async {
    showMessage(context, '${'new_order'.tr()} - ${'table_number'.tr()} $table', color: Colors.green[800]);
    try {
      await _player.stop();
      await _player.play(AssetSource('sounds/new_order.wav'));
    } catch (e) {
      debugPrint('Sound failed: $e');
    }
  }

  Future<void> _change(int id, Future<void> Function() action, String message) async {
    if (!_busy.add(id)) return;
    setState(() {});
    final done = await runAction(context, action);
    if (!mounted) return;
    setState(() {
      _busy.remove(id);
      if (done) {
        _pending?.removeWhere((o) => o.id == id);
        _completed?.removeWhere((o) => o.id == id);
      }
    });
    if (done) showMessage(context, message.tr());
  }

  Future<void> _complete(int id) => _change(id, () => Api.instance.completeOrder(id), 'order_completed');

  Future<void> _confirmDelete(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: const Color(0xFFF7F3EB),
        title: Text('delete_order_title'.tr(), style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.brown)),
        content: Text('delete_order_msg'.tr()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('cancel'.tr())),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red[700], foregroundColor: Colors.white),
            onPressed: () => Navigator.pop(context, true),
            child: Text('delete_btn'.tr()),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _change(id, () => Api.instance.deleteOrder(id), 'order_deleted_success');
    }
  }

  void _open(Widget screen) => Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

  String _time(DateTime? t) =>
      t == null ? '' : '  (${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')})';

  @override
  Widget build(BuildContext context) {
    final orders = _showCompleted ? _completed : _pending;

    return Scaffold(
      appBar: AppBar(
        title: Text('orders_list'.tr(), style: const TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: const Color(0xFF6D4C41),
        foregroundColor: Colors.white,
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _refresh),
          PopupMenuButton<String>(
            icon: const Icon(Icons.language),
            onSelected: (code) => context.setLocale(Locale(code)),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'ckb', child: Text('کوردی')),
              PopupMenuItem(value: 'ar', child: Text('عربي')),
              PopupMenuItem(value: 'en', child: Text('English')),
            ],
          ),
          PopupMenuButton<VoidCallback>(
            onSelected: (action) => action(),
            itemBuilder: (_) => [
              PopupMenuItem(value: () => _open(const MenuManagementScreen()), child: Text('menu_management'.tr())),
              PopupMenuItem(value: () => _open(const TablesScreen()), child: Text('tables'.tr())),
              PopupMenuItem(value: () => _open(const AnalyticsScreen()), child: Text('analytics_title'.tr())),
              PopupMenuItem(value: Api.instance.logout, child: Text('logout'.tr())),
            ],
          ),
        ],
      ),
      body: Column(
        children: [
          if (_offline)
            Container(
              width: double.infinity,
              color: Colors.red[700],
              padding: const EdgeInsets.all(8),
              child: Text(
                'server_error'.tr(),
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: SegmentedButton<bool>(
              segments: [
                ButtonSegment(value: false, label: Text('${'pending'.tr()} (${_pending?.length ?? 0})')),
                ButtonSegment(value: true, label: Text('completed'.tr())),
              ],
              selected: {_showCompleted},
              onSelectionChanged: (value) {
                setState(() => _showCompleted = value.first);
                _refresh();
              },
            ),
          ),
          Expanded(child: _buildBody(orders)),
        ],
      ),
    );
  }

  Widget _buildBody(List<CafeOrder>? orders) {
    if (orders == null) {
      return _offline
          ? ServerErrorView(onRetry: _refresh)
          : const Center(child: CircularProgressIndicator(color: Colors.brown));
    }
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.coffee_rounded, size: 100, color: Color(0xFFA1887F)),
            const SizedBox(height: 20),
            Text('no_orders'.tr(), style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.brown[700])),
          ],
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 500,
        mainAxisExtent: 390,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: orders.length,
      itemBuilder: (context, index) => _buildCard(orders[index]),
    );
  }

  Widget _buildCard(CafeOrder order) {
    return Card(
      color: Colors.white,
      elevation: 3,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Row(
                  children: [
                    CircleAvatar(
                      radius: 18,
                      backgroundColor: Colors.brown[400],
                      child: Text(
                        order.tableNumber,
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${'table_number'.tr()} ${order.tableNumber}${_time(order.createdAt)}',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                    ),
                  ],
                ),
                //delete order
                IconButton(
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(),
                  icon: const Icon(Icons.delete_outline, color: Colors.red, size: 24),
                  onPressed: () {
                    _confirmDelete(order.id);
                  },
                ),
              ],
            ),
            
            const Divider(height: 16, thickness: 1, color: Color(0xFFEFEBE9)),
            
            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ...order.items.map((item) => Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4.0),
                      child: Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: Colors.brown[100],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '${item.quantity}x',
                              style: TextStyle(color: Colors.brown[800], fontWeight: FontWeight.bold, fontSize: 12),
                            ),
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              item.productName ?? 'unknown'.tr(),
                              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          Text(
                            '${(item.price * item.quantity).toInt()}',
                            style: const TextStyle(color: Colors.grey, fontSize: 12),
                          ),
                        ],
                      ),
                    )),

                    if (order.note != null && order.note!.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.orange[50],
                          border: Border.all(color: Colors.orange[200]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Icon(Icons.speaker_notes, size: 18, color: Colors.orange[800]),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                '${'note'.tr()}: ${order.note}',
                                style: TextStyle(color: Colors.orange[900], fontSize: 13, fontWeight: FontWeight.bold),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ]
                  ],
                ),
              ),
            ),

            const Divider(height: 16, thickness: 1, color: Color(0xFFEFEBE9)),
            
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${'total'.tr()}:',
                  style: TextStyle(color: Colors.brown[800], fontWeight: FontWeight.bold, fontSize: 14),
                ),
                Text(
                  '${order.totalPrice.toInt()} IQD',
                  style: const TextStyle(color: Colors.green, fontWeight: FontWeight.w900, fontSize: 15),
                ),
              ],
            ),
            if (order.status == 'pending') ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green[700],
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _busy.contains(order.id) ? null : () => _complete(order.id),
                  icon: const Icon(Icons.check),
                  label: Text('complete_order'.tr()),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
