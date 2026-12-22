import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../api.dart';
import '../design.dart';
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
  
  List daily = [];
  double todayRevenue = 0;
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
        daily = data['daily'] ?? [];
        todayRevenue = (data['today_revenue'] as num? ?? 0).toDouble();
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

  Widget _heading(String text) => Padding(
        padding: const EdgeInsets.only(top: 26, bottom: 12),
        child: Text(text, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w800, color: AppColors.green)),
      );

  Widget _headerStat(String label, String value) => Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(color: Color(0xFFD5E0D9), fontSize: 12),
              ),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w800, fontSize: 18),
                ),
              ),
            ],
          ),
        ),
      );

  /// داهاتی 7 ڕۆژی ڕابردوو. ئەمڕۆ بە زێڕین.
  Widget _chart() {
    final values = [for (final day in daily) (day['revenue'] as num).toDouble()];
    final highest = values.fold<double>(0, (a, b) => b > a ? b : a);

    return SoftCard(
      child: SizedBox(
        height: 190,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (var i = 0; i < daily.length; i++)
              Expanded(
                child: Semantics(
                  label: '${daily[i]['date']}: ${money(values[i])} ${'currency'.tr()}',
                  excludeSemantics: true,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 4),
                    child: Column(
                      children: [
                        SizedBox(
                          height: 20,
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              values[i] == 0 ? '' : compactMoney(values[i]),
                              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700),
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Expanded(
                          child: Align(
                            alignment: Alignment.bottomCenter,
                            child: FractionallySizedBox(
                              heightFactor: highest == 0 ? 0.03 : (values[i] / highest).clamp(0.03, 1),
                              child: Container(
                                constraints: const BoxConstraints(maxWidth: 46),
                                decoration: BoxDecoration(
                                  color: values[i] == 0
                                      ? AppColors.sand
                                      : i == daily.length - 1
                                          ? AppColors.gold
                                          : AppColors.greenLight,
                                  borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 6),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            i == daily.length - 1 ? 'today'.tr() : _dayLabel(daily[i]['date']),
                            style: const TextStyle(fontSize: 12, color: AppColors.muted),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _dayLabel(String date) {
    final d = DateTime.parse(date);
    return '${d.month}/${d.day}';
  }

  Widget _topProduct(int rank, Map item, int highest) {
    final sold = (item['total_sold'] as num).toInt();
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: SoftCard(
        padding: const EdgeInsets.all(10),
        child: Row(
          children: [
            ProductPhoto(url: item['product']?['image_url'], size: 60),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$rank. ${item['product']?['name'] ?? 'unknown'.tr()}',
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                  const SizedBox(height: 6),
                  LinearProgressIndicator(
                    value: highest == 0 ? 0 : sold / highest,
                    minHeight: 8,
                    borderRadius: BorderRadius.circular(9),
                    color: rank == 1 ? AppColors.gold : AppColors.greenLight,
                    backgroundColor: AppColors.sand,
                  ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Text('$sold', style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 20, color: AppColors.green)),
            const SizedBox(width: 6),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final highest = topProducts.isEmpty ? 0 : (topProducts.first['total_sold'] as num).toInt();

    return Column(
      children: [
        PageHeader(
          title: 'nav_sales'.tr(),
          actions: [HeaderButton(icon: Icons.refresh_rounded, tooltip: 'refresh'.tr(), onPressed: fetchAnalytics)],
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('today_revenue'.tr(), style: const TextStyle(color: Color(0xFFD5E0D9))),
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  '${money(todayRevenue)} ${'currency'.tr()}',
                  style: const TextStyle(color: Color(0xFFF0CF9C), fontWeight: FontWeight.w800, fontSize: 34, height: 1.4),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  _headerStat('total_revenue'.tr(), '${money(totalRevenue)} ${'currency'.tr()}'),
                  const SizedBox(width: 12),
                  _headerStat('total_items_sold'.tr(), money(totalItems)),
                ],
              ),
            ],
          ),
        ),
        Expanded(
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : hasError
                  ? ServerErrorView(onRetry: fetchAnalytics)
                  : CenteredContent(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                        children: [
                          if (daily.isNotEmpty) ...[_heading('last_7_days'.tr()), _chart()],
                          _heading('top_sellers'.tr()),
                          if (topProducts.isEmpty)
                            Text('no_data'.tr(), style: const TextStyle(color: AppColors.muted)),
                          for (var i = 0; i < topProducts.length; i++) _topProduct(i + 1, topProducts[i], highest),
                          _heading('todays_logs'.tr()),
                          if (recentLogs.isEmpty)
                            Text('no_sales_today'.tr(), style: const TextStyle(color: AppColors.muted))
                          else
                            SoftCard(
                              child: Column(
                                children: [
                                  for (final (i, log) in recentLogs.indexed) ...[
                                    if (i > 0)
                                      const Padding(padding: EdgeInsets.symmetric(vertical: 9), child: DashedLine()),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Text(
                                            '${log['amount_sold']}× ${log['product']?['name'] ?? 'unknown'.tr()}',
                                            style: const TextStyle(fontWeight: FontWeight.w600),
                                          ),
                                        ),
                                        Text(
                                          formatTime(log['sale_date']),
                                          style: const TextStyle(color: AppColors.muted),
                                        ),
                                      ],
                                    ),
                                  ],
                                ],
                              ),
                            ),
                        ],
                      ),
                    ),
        ),
      ],
    );
  }
}
