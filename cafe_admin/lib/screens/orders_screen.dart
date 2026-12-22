import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../api.dart';
import '../design.dart';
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

  /// چەند خولەکە داواکارییەکە چاوەڕێیە.
  int _minutes(CafeOrder order) {
    final minutes = order.createdAt == null ? 0 : DateTime.now().difference(order.createdAt!).inMinutes;
    return minutes < 0 ? 0 : minutes;
  }

  String _age(CafeOrder order) {
    final t = order.createdAt;
    if (t == null) return '';
    final clock = '${t.hour.toString().padLeft(2, '0')}:${t.minute.toString().padLeft(2, '0')}';
    final minutes = _minutes(order);
    if (order.status != 'pending' || minutes >= 180) return clock;
    return minutes == 0 ? 'just_now'.tr() : 'minutes_ago'.tr(args: ['$minutes']);
  }

  @override
  Widget build(BuildContext context) {
    final orders = _showCompleted ? _completed : _pending;
    final waitingTotal = (_pending ?? []).fold<double>(0, (sum, o) => sum + o.totalPrice);

    return Column(
      children: [
        PageHeader(
          title: 'nav_orders'.tr(),
          subtitle: Row(
            children: [
              Container(
                width: 9,
                height: 9,
                margin: const EdgeInsetsDirectional.only(end: 7),
                decoration: BoxDecoration(
                  color: _offline ? const Color(0xFFFF9A85) : const Color(0xFF8FDDB0),
                  shape: BoxShape.circle,
                ),
              ),
              Flexible(child: Text((_offline ? 'server_error' : 'live').tr())),
            ],
          ),
          actions: [
            PopupMenuButton<String>(
              tooltip: 'language'.tr(),
              onSelected: (code) => context.setLocale(Locale(code)),
              itemBuilder: (_) => const [
                PopupMenuItem(value: 'ckb', child: Text('کوردی')),
                PopupMenuItem(value: 'ar', child: Text('عربي')),
                PopupMenuItem(value: 'en', child: Text('English')),
              ],
              child: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(color: Colors.white.withValues(alpha: 0.13), shape: BoxShape.circle),
                child: const Icon(Icons.language_rounded, color: Colors.white, size: 22),
              ),
            ),
            HeaderButton(icon: Icons.logout_rounded, tooltip: 'logout'.tr(), onPressed: Api.instance.logout),
          ],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _summary('pending'.tr(), '${_pending?.length ?? 0}'),
                  const SizedBox(width: 12),
                  _summary('waiting_total'.tr(), '${money(waitingTotal)} ${'currency'.tr()}', flex: 2),
                ],
              ),
              const SizedBox(height: 14),
              PillTabs<bool>(
                onDark: true,
                items: {false: 'pending'.tr(), true: 'completed'.tr()},
                selected: _showCompleted,
                onSelected: (value) {
                  setState(() => _showCompleted = value);
                  _refresh();
                },
              ),
            ],
          ),
        ),
        Expanded(child: _buildBody(orders)),
      ],
    );
  }

  Widget _summary(String label, String value, {int flex = 1}) => Expanded(
        flex: flex,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(label, style: const TextStyle(color: Color(0xFFD5E0D9), fontSize: 12)),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: const TextStyle(color: Color(0xFFF0CF9C), fontWeight: FontWeight.w800, fontSize: 21),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _buildBody(List<CafeOrder>? orders) {
    if (orders == null) {
      return _offline ? ServerErrorView(onRetry: _refresh) : const Center(child: CircularProgressIndicator());
    }
    if (orders.isEmpty) return EmptyView(icon: Icons.coffee_rounded, text: 'no_orders'.tr());

    return CenteredContent(
      child: RefreshIndicator(
        onRefresh: _refresh,
        child: GridView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 440,
            mainAxisExtent: 336,
            crossAxisSpacing: 16,
            mainAxisSpacing: 16,
          ),
          itemCount: orders.length,
          itemBuilder: (context, i) => Appear(key: ValueKey(orders[i].id), child: _buildCard(orders[i])),
        ),
      ),
    );
  }

  Widget _buildCard(CafeOrder order) {
    // زیاتر لە 15 خولەک چاوەڕوانی: بە سوور دیاری دەکرێت
    final late = order.status == 'pending' && _minutes(order) >= 15;

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                constraints: const BoxConstraints(minWidth: 54),
                height: 54,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                alignment: Alignment.center,
                decoration: BoxDecoration(color: AppColors.green, borderRadius: BorderRadius.circular(20)),
                child: Text(
                  order.tableNumber,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 22),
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
                    Row(
                      children: [
                        Icon(Icons.schedule_rounded, size: 15, color: late ? AppColors.danger : AppColors.muted),
                        const SizedBox(width: 4),
                        Text(
                          _age(order),
                          style: TextStyle(
                            color: late ? AppColors.danger : AppColors.muted,
                            fontSize: 13,
                            fontWeight: late ? FontWeight.w800 : FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'delete_btn'.tr(),
                icon: const Icon(Icons.delete_outline_rounded, color: AppColors.danger),
                onPressed: _busy.contains(order.id) ? null : () => _confirmDelete(order.id),
              ),
            ],
          ),
          const Padding(padding: EdgeInsets.symmetric(vertical: 13), child: DashedLine()),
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
                        const SizedBox(width: 8),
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
          const Padding(padding: EdgeInsets.symmetric(vertical: 13), child: DashedLine()),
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
                  icon: const Icon(Icons.check_rounded, size: 20),
                  label: Text('complete_order'.tr()),
                )
              else
                const Icon(Icons.check_circle_rounded, color: AppColors.greenLight),
            ],
          ),
        ],
      ),
    );
  }
}
