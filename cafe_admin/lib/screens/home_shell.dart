import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../design.dart';
import 'analytics_screen.dart';
import 'menu_management_screen.dart';
import 'orders_screen.dart';
import 'tables_screen.dart';

/// شاشەی سەرەکی: داواکارییەکان هەمیشە لە پشتەوە کار دەکەن، تەنانەت لە بەشەکانی تریشدا.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final ValueNotifier<int> _pending = ValueNotifier(0);
  final GlobalKey _pagesKey = GlobalKey();
  int _index = 0;

  @override
  void dispose() {
    _pending.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;

    // key: گۆڕینی قەبارەی پەنجەرە شاشەکان لەناو نابات
    final pages = IndexedStack(
      key: _pagesKey,
      index: _index,
      sizing: StackFit.expand,
      children: [
        OrdersScreen(pendingCount: _pending),
        // ئەوانی تر هەر جارێک دەکرێنەوە داتای نوێ دەهێنن
        _index == 1 ? const MenuManagementScreen() : const SizedBox(),
        _index == 2 ? const TablesScreen() : const SizedBox(),
        _index == 3 ? const AnalyticsScreen() : const SizedBox(),
      ],
    );
    final nav = ValueListenableBuilder<int>(
      valueListenable: _pending,
      builder: (_, count, _) => FloatingNav(
        vertical: wide,
        index: _index,
        badge: count,
        onTap: (i) => setState(() => _index = i),
        items: [
          NavItem(Icons.receipt_long_rounded, 'nav_orders'.tr()),
          NavItem(Icons.local_cafe_rounded, 'nav_menu'.tr()),
          NavItem(Icons.qr_code_2_rounded, 'nav_tables'.tr()),
          NavItem(Icons.bar_chart_rounded, 'nav_sales'.tr()),
        ],
      ),
    );

    return Scaffold(
      body: wide ? Row(children: [nav, Expanded(child: pages)]) : pages,
      bottomNavigationBar: wide ? null : nav,
    );
  }
}
