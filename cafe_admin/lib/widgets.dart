import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'api.dart';
import 'theme.dart';

void showMessage(BuildContext context, String text, {Color? color}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
      backgroundColor: color ?? AppColors.green,
    ));
}

/// کارێک جێبەجێ دەکات و ئەگەر سەرنەکەوت پەیامێک پیشان دەدات، لەجیاتی ئەوەی بێدەنگ بێت.
Future<bool> runAction(BuildContext context, Future<void> Function() action) async {
  try {
    await action();
    return true;
  } catch (e) {
    if (context.mounted) {
      final key = e is ApiException && e.statusCode == 422 ? 'invalid_data' : 'server_error';
      showMessage(context, key.tr(), color: Colors.red[700]);
    }
    return false;
  }
}

/// ژمارەی کوردی و عەرەبیش قبووڵ دەکات (٢٥٠٠ یان ۲۵۰۰ یان 2,500).
double? parsePrice(String text) {
  var value = text.trim().replaceAll(',', '').replaceAll('٬', '');
  for (var i = 0; i < 10; i++) {
    value = value.replaceAll('٠١٢٣٤٥٦٧٨٩'[i], '$i').replaceAll('۰۱۲۳۴۵۶۷۸۹'[i], '$i');
  }
  final price = double.tryParse(value);
  return price != null && price.isFinite && price >= 0 ? price : null;
}

class ServerErrorView extends StatelessWidget {
  final VoidCallback onRetry;
  const ServerErrorView({super.key, required this.onRetry});

  @override
  Widget build(BuildContext context) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cloud_off, size: 70, color: AppColors.muted),
            const SizedBox(height: 12),
            Text('server_error'.tr()),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onRetry, child: Text('retry'.tr())),
          ],
        ),
      );
}

/// 12500 -> 12,500
String money(num value) => value.round().toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+$)'), (_) => ',');

/// 12500 -> 12.5K ، 1250000 -> 1.3M (بۆ سەر ستوونەکانی چارت)
String compactMoney(num value) {
  String short(double v) => v.toStringAsFixed(1).replaceAll('.0', '');
  if (value >= 999950) return '${short(value / 1000000)}M';
  if (value >= 1000) return '${short(value / 1000)}K';
  return '${value.round()}';
}

/// کارتی خڕی سپی کە لە هەموو شاشەکاندا بەکاردێت.
class SoftCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;
  const SoftCard({super.key, required this.child, this.padding = const EdgeInsets.all(16), this.color = AppColors.card});

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(24),
          boxShadow: [BoxShadow(color: AppColors.green.withValues(alpha: 0.07), blurRadius: 18, offset: const Offset(0, 6))],
        ),
        child: child,
      );
}

/// وێنەی بەرهەم لەسەر پاشبنەمایەکی کاڵ؛ وێنەی بێ پاشبنەماش جوان دەردەکەوێت.
class ProductPhoto extends StatelessWidget {
  final String? url;
  final double? size;
  final double radius;
  const ProductPhoto({super.key, required this.url, this.size, this.radius = 18});

  @override
  Widget build(BuildContext context) {
    const fallback = Center(child: Icon(Icons.local_cafe_rounded, color: AppColors.gold, size: 30));
    return Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF4ECE1), AppColors.sand],
        ),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: url == null
          ? fallback
          : ClipRRect(
              borderRadius: BorderRadius.circular(radius - 6),
              child: Image.network(
                url!,
                fit: BoxFit.contain,
                // بۆ ئەوەی لە Chrome ـیش وێنەکان دەربکەون
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                errorBuilder: (_, _, _) => fallback,
              ),
            ),
    );
  }
}
