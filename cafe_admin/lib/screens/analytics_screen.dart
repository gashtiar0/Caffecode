import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../api.dart';
import '../theme.dart';
import '../widgets.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  bool isLoading = true;
  bool hasError = false;
  List topProducts = [];
  List recentLogs = [];
  
  double totalRevenue = 0;
  int totalItems = 0;

  @override
  void initState() {
    super.initState();
    fetchAnalytics();
  }

  Future<void> fetchAnalytics() async {
    setState(() {
      isLoading = true;
      hasError = false;
    });
    try {
      final data = await Api.instance.analytics();
      if (!mounted) return;
      setState(() {
        topProducts = data['top_products'];
        recentLogs = data['recent_logs'];
        totalRevenue = (data['total_revenue'] as num? ?? 0).toDouble();
        totalItems = (data['total_items'] as num? ?? 0).toInt();
      });
    } catch (e) {
      debugPrint('Analytics failed: $e');
      if (mounted) setState(() => hasError = true);
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  String formatTime(String dateTimeStr) {
    try {
      DateTime dt = DateTime.parse(dateTimeStr).toLocal();
      return '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}';
    } catch (e) {
      return dateTimeStr;
    }
  }

  Widget _stat(IconData icon, String label, String value, {bool dark = false}) => Expanded(
        child: SoftCard(
          color: dark ? AppColors.green : AppColors.card,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: AppColors.gold, size: 28),
              const SizedBox(height: 10),
              Text(label, style: TextStyle(color: dark ? Colors.white70 : AppColors.muted, fontSize: 13)),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: TextStyle(
                    fontWeight: FontWeight.w800,
                    fontSize: 22,
                    color: dark ? Colors.white : AppColors.green,
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _heading(String text) => Padding(
        padding: const EdgeInsets.only(top: 26, bottom: 12),
        child: Text(text, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800, color: AppColors.green)),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('nav_sales'.tr()),
        actions: [IconButton(icon: const Icon(Icons.refresh), onPressed: fetchAnalytics)],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : hasError
              ? ServerErrorView(onRetry: fetchAnalytics)
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                  children: [
                    IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          _stat(
                            Icons.payments_outlined,
                            'total_revenue'.tr(),
                            '${money(totalRevenue)} ${'currency'.tr()}',
                            dark: true,
                          ),
                          const SizedBox(width: 12),
                          _stat(Icons.shopping_bag_outlined, 'total_items_sold'.tr(), money(totalItems)),
                        ],
                      ),
                    ),
                    _heading('top_sellers'.tr()),
                    if (topProducts.isEmpty) Text('no_data'.tr(), style: const TextStyle(color: AppColors.muted)),
                    for (final item in topProducts)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: SoftCard(
                          padding: const EdgeInsets.all(10),
                          child: Row(
                            children: [
                              ProductPhoto(url: item['product']?['image_url'], size: 52),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Text(
                                  item['product']?['name'] ?? 'unknown'.tr(),
                                  style: const TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                              Text(
                                '${item['total_sold']}',
                                style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 18, color: AppColors.green),
                              ),
                              const SizedBox(width: 8),
                            ],
                          ),
                        ),
                      ),
                    _heading('todays_logs'.tr()),
                    if (recentLogs.isEmpty)
                      Text('no_sales_today'.tr(), style: const TextStyle(color: AppColors.muted)),
                    if (recentLogs.isNotEmpty)
                      SoftCard(
                        child: Column(
                          children: [
                            for (final log in recentLogs)
                              Padding(
                                padding: const EdgeInsets.symmetric(vertical: 6),
                                child: Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        '${log['amount_sold']}× ${log['product']?['name'] ?? 'unknown'.tr()}',
                                        style: const TextStyle(fontWeight: FontWeight.w600),
                                      ),
                                    ),
                                    Text(formatTime(log['sale_date']), style: const TextStyle(color: AppColors.muted)),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                  ],
                ),
    );
  }
}
