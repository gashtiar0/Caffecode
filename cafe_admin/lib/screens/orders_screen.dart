import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../api.dart';
import '../models.dart';
import '../theme.dart';
import '../widgets.dart';

class OrdersScreen extends StatefulWidget {
  final ValueNotifier<int> pendingCount;
  const OrdersScreen({super.key, required this.pendingCount});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> with WidgetsBindingObserver {
  static const _pollEvery = Duration(seconds: 5);

  AudioPlayer? _player;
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
    _player?.dispose();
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
      widget.pendingCount.value = pending.length;
      if (hasNew) _alertNewOrder(pending.last.tableNumber);
    } catch (e) {
      debugPrint('Refresh failed: $e');
      if (mounted) setState(() => _offline = true);
    } finally {
      _loading = false;
    }
  }

  Future<void> _alertNewOrder(String table) async {
    showMessage(context, '${'new_order'.tr()} - ${'table_number'.tr()} $table', color: AppColors.greenLight);
    try {
      final player = _player ??= AudioPlayer();
      await player.stop();
      await player.play(AssetSource('sounds/new_order.wav'));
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
    widget.pendingCount.value = _pending?.length ?? 0;
    if (done) showMessage(context, message.tr());
  }

  Future<void> _complete(int id) => _change(id, () => Api.instance.completeOrder(id), 'order_completed');

  Future<void> _confirmDelete(int id) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('delete_order_title'.tr()),
        content: Text('delete_order_msg'.tr()),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text('cancel'.tr())),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.danger),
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

  String _time(DateTime? t) =>
      t == null ? '' : '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final orders = _showCompleted ? _completed : _pending;

    return Scaffold(
      appBar: AppBar(
        title: Text('nav_orders'.tr()),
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
          IconButton(icon: const Icon(Icons.logout), tooltip: 'logout'.tr(), onPressed: Api.instance.logout),
        ],
      ),
      body: Column(
        children: [
          if (_offline)
            Container(
              width: double.infinity,
              color: AppColors.danger,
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
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                backgroundColor: AppColors.card,
                selectedBackgroundColor: AppColors.green,
                selectedForegroundColor: Colors.white,
                side: const BorderSide(color: AppColors.sand),
                textStyle: const TextStyle(fontFamily: 'Vazirmatn', fontWeight: FontWeight.w700),
              ),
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
          : const Center(child: CircularProgressIndicator());
    }
    if (orders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.coffee_outlined, size: 90, color: AppColors.gold),
            const SizedBox(height: 20),
            Text('no_orders'.tr(), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppColors.muted)),
          ],
        ),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 500,
        mainAxisExtent: 330,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: orders.length,
      itemBuilder: (context, index) => _buildCard(orders[index]),
    );
  }

  Widget _buildCard(CafeOrder order) {
    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                constraints: const BoxConstraints(minWidth: 46),
                height: 46,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: AppColors.green, borderRadius: BorderRadius.circular(16)),
                child: Text(
                  order.tableNumber,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${'table_number'.tr()} ${order.tableNumber}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
                    ),
                    Text(_time(order.createdAt), style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'delete_btn'.tr(),
                icon: const Icon(Icons.delete_outline, color: AppColors.danger),
                onPressed: _busy.contains(order.id) ? null : () => _confirmDelete(order.id),
              ),
            ],
          ),
          const Divider(height: 24),
          Expanded(
            child: ListView(
              padding: EdgeInsets.zero,
              children: [
                for (final item in order.items)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 2),
                          decoration: BoxDecoration(color: AppColors.sand, borderRadius: BorderRadius.circular(99)),
                          child: Text('${item.quantity}×', style: const TextStyle(fontWeight: FontWeight.w800)),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            item.productName ?? 'unknown'.tr(),
                            style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
                          ),
                        ),
                        Text(money(item.price * item.quantity), style: const TextStyle(color: AppColors.muted)),
                      ],
                    ),
                  ),
                if (order.note != null && order.note!.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.only(top: 4),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: AppColors.gold.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: Text(
                      '${'note'.tr()}: ${order.note}',
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
              ],
            ),
          ),
          const Divider(height: 24),
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('total'.tr(), style: const TextStyle(color: AppColors.muted, fontSize: 13)),
                    Text(
                      '${money(order.totalPrice)} ${'currency'.tr()}',
                      style: const TextStyle(color: AppColors.green, fontWeight: FontWeight.w800, fontSize: 18),
                    ),
                  ],
                ),
              ),
              if (order.status == 'pending')
                ElevatedButton.icon(
                  onPressed: _busy.contains(order.id) ? null : () => _complete(order.id),
                  icon: const Icon(Icons.check, size: 20),
                  label: Text('complete_order'.tr()),
                )
              else
                const Icon(Icons.check_circle, color: AppColors.greenLight),
            ],
          ),
        ],
      ),
    );
  }
}
