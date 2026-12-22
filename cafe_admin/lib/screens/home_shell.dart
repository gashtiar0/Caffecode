import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../theme.dart';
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
  int _index = 0;

  @override
  void dispose() {
    _pending.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          OrdersScreen(pendingCount: _pending),
          // ئەوانی تر هەر جارێک دەکرێنەوە داتای نوێ دەهێنن
          _index == 1 ? const MenuManagementScreen() : const SizedBox(),
          _index == 2 ? const TablesScreen() : const SizedBox(),
          _index == 3 ? const AnalyticsScreen() : const SizedBox(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (i) => setState(() => _index = i),
        destinations: [
          NavigationDestination(
            icon: ValueListenableBuilder<int>(
              valueListenable: _pending,
              builder: (_, count, _) => Badge(
                isLabelVisible: count > 0,
                backgroundColor: AppColors.gold,
                textColor: Colors.black,
                label: Text('$count'),
                child: const Icon(Icons.receipt_long_outlined),
              ),
            ),
            label: 'nav_orders'.tr(),
          ),
          NavigationDestination(icon: const Icon(Icons.local_cafe_outlined), label: 'nav_menu'.tr()),
          NavigationDestination(icon: const Icon(Icons.qr_code_2), label: 'nav_tables'.tr()),
          NavigationDestination(icon: const Icon(Icons.bar_chart_rounded), label: 'nav_sales'.tr()),
        ],
      ),
    );
  }
}
