import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../api.dart';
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
      return "${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')} - ${dt.year}/${dt.month}/${dt.day}";
    } catch (e) {
      return dateTimeStr;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F3EB),
      appBar: AppBar(
        title: Text('analytics_title'.tr(), style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Tahoma')),
        centerTitle: true,
        backgroundColor: const Color(0xFF6D4C41),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: fetchAnalytics,
          )
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator(color: Colors.brown))
          : hasError
          ? ServerErrorView(onRetry: fetchAnalytics)
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Total stats cards with coffee shop theme (Brown and Orange)
                  Row(
                    children: [
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16.0),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [BoxShadow(color: Colors.brown.withValues(alpha: 0.1), blurRadius: 5, offset: const Offset(0, 3))],
                            border: Border.all(color: Colors.orange[200]!, width: 2),
                          ),
                          child: Column(
                            children: [
                              Icon(Icons.attach_money, color: Colors.orange[700], size: 32),
                              const SizedBox(height: 8),
                              Text('total_revenue'.tr(), style: TextStyle(fontFamily: 'Tahoma', color: Colors.brown[800], fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              Text('${totalRevenue.toInt()} IQD', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.brown[900])),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Container(
                          padding: const EdgeInsets.all(16.0),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [BoxShadow(color: Colors.brown.withValues(alpha: 0.1), blurRadius: 5, offset: const Offset(0, 3))],
                            border: Border.all(color: Colors.orange[200]!, width: 2),
                          ),
                          child: Column(
                            children: [
                              Icon(Icons.shopping_bag_outlined, color: Colors.orange[700], size: 32),
                              const SizedBox(height: 8),
                              Text('total_items_sold'.tr(), style: TextStyle(fontFamily: 'Tahoma', color: Colors.brown[800], fontWeight: FontWeight.w600)),
                              const SizedBox(height: 4),
                              Text('$totalItems', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20, color: Colors.brown[900])),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 25),
                  const Divider(color: Colors.brown, thickness: 1),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Icon(Icons.star, color: Colors.orange[700]),
                      const SizedBox(width: 8),
                      Text(
                        'top_sellers'.tr(),
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.brown[800], fontFamily: 'Tahoma'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  
                  if (topProducts.isEmpty)
                    Text('no_data'.tr(), style: const TextStyle(fontFamily: 'Tahoma')),
                  
                  SizedBox(
                    height: 140,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: topProducts.length,
                      itemBuilder: (context, index) {
                        var item = topProducts[index];
                        String productName = item['product'] != null ? item['product']['name'] : 'unknown'.tr();
                        
                        return Container(
                          width: 130,
                          margin: const EdgeInsets.only(left: 12, right: 12), 
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(15),
                            boxShadow: [BoxShadow(color: Colors.brown.withValues(alpha: 0.1), blurRadius: 5, offset: const Offset(0, 3))],
                            border: Border.all(color: Colors.orange[200]!, width: 2),
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              CircleAvatar(
                                backgroundColor: Colors.orange[100],
                                radius: 25,
                                child: Text(
                                  '${item['total_sold']}',
                                  style: TextStyle(color: Colors.orange[900], fontWeight: FontWeight.bold, fontSize: 20),
                                ),
                              ),
                              const SizedBox(height: 10),
                              Text(
                                productName,
                                textAlign: TextAlign.center,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14, fontFamily: 'Tahoma'),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 30),
                  const Divider(color: Colors.brown, thickness: 1),
                  const SizedBox(height: 20),

                  Row(
                    children: [
                      Icon(Icons.receipt_long, color: Colors.brown[600]),
                      const SizedBox(width: 8),
                      Text(
                        'todays_logs'.tr(),
                        style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.brown[800], fontFamily: 'Tahoma'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  if (recentLogs.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(20),
                      alignment: Alignment.center,
                      child: Text('no_sales_today'.tr(), style: TextStyle(color: Colors.brown[400], fontFamily: 'Tahoma')),
                    ),

                  ListView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: recentLogs.length,
                    itemBuilder: (context, index) {
                      var log = recentLogs[index];
                      String productName = log['product'] != null ? log['product']['name'] : 'unknown'.tr();
                      
                      return Card(
                        margin: const EdgeInsets.only(bottom: 10),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        elevation: 1,
                        child: ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: Colors.green[100],
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Text(
                              '+${log['amount_sold']}',
                              style: TextStyle(color: Colors.green[800], fontWeight: FontWeight.bold, fontSize: 16),
                            ),
                          ),
                          title: Text(productName, style: const TextStyle(fontWeight: FontWeight.bold, fontFamily: 'Tahoma')),
                          subtitle: Text(formatTime(log['sale_date']), style: const TextStyle(fontFamily: 'Tahoma')),
                          trailing: const Icon(Icons.check_circle, color: Colors.green, size: 20),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
    );
  }
}
