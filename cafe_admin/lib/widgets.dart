import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'api.dart';

void showMessage(BuildContext context, String text, {Color? color}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
      backgroundColor: color ?? Colors.brown[800],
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
            const Icon(Icons.cloud_off, size: 70, color: Color(0xFFA1887F)),
            const SizedBox(height: 12),
            Text('server_error'.tr()),
            const SizedBox(height: 12),
            ElevatedButton(onPressed: onRetry, child: Text('retry'.tr())),
          ],
        ),
      );
}
