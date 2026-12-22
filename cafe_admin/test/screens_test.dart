import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:cafe_admin/api.dart';
import 'package:cafe_admin/main.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// هەموو شاشەکان لە قەبارەی مۆبایلدا دەکاتەوە، بە سێرڤەرێکی ساختە.
/// ئەگەر شتێک لە شاشە دەربچێت (overflow) تاقیکردنەوەکە سەرناکەوێت.
void main() {
  final completed = <String>[];

  Map<String, dynamic> product(int id, String name, int price) =>
      {'id': id, 'name': name, 'price': '$price.00', 'is_available': id != 2, 'image_url': 'http://x/$id.png', 'category': id == 1 ? 'hot' : 'dessert'};

  http.Response reply(http.Request request) {
    final path = request.url.path;
    Object body = {'status': 'success'};
    if (path.endsWith('/login')) body = {'token': 't'};
    if (path.endsWith('/complete')) completed.add(path);
    if (path.endsWith('/orders')) {
      body = {
        'data': [
          if (request.url.queryParameters['status'] == 'pending' && completed.isEmpty)
            {
              'id': 1,
              'table': {'table_number': '5'},
              'total_price': '1250000.00',
              'status': 'pending',
              'note': 'بێ شەکر تکایە',
              'created_at': DateTime.now().toUtc().subtract(const Duration(minutes: 18)).toIso8601String(),
              'items': [
                {'product': product(1, 'کاپۆچینۆ', 3000), 'quantity': 2, 'price': '3000.00'},
                {'product': product(2, 'کێکی فراولە لەگەڵ کرێمی تازە', 4500), 'quantity': 1, 'price': '4500.00'},
              ],
            },
        ],
      };
    }
    if (path.endsWith('/products')) {
      body = {
        'data': [product(1, 'کاپۆچینۆ', 3000), product(2, 'کێکی فراولە لەگەڵ کرێمی تازە', 4500)],
      };
    }
    if (path.endsWith('/tables')) {
      body = {
        'data': [
          for (final n in ['1', '2', '3']) {'id': 1, 'table_number': n, 'print_path': '/x'},
        ],
      };
    }
    if (path.endsWith('/analytics')) {
      body = {
        'top_products': [
          {'total_sold': 42, 'product': product(1, 'کاپۆچینۆ', 3000)},
        ],
        'recent_logs': [
          {'amount_sold': 2, 'sale_date': '2026-12-22T08:05:00Z', 'product': product(1, 'کاپۆچینۆ', 3000)},
        ],
        'daily': [
          for (var i = 1; i <= 7; i++) {'date': '2026-12-0$i', 'revenue': i == 3 ? 0 : i * 187500},
        ],
        'today_revenue': 1312500,
        'total_revenue': 12650000,
        'total_items': 1342,
      };
    }
    return http.Response(json.encode(body), 200, headers: {'content-type': 'application/json; charset=utf-8'});
  }

  testWidgets('login, orders, menu, tables and sales fit a phone screen', (tester) async {
    tester.view.physicalSize = const Size(780, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    debugDisableShadows = false;
    SharedPreferences.setMockInitialValues({});
    await tester.runAsync(() async {
      final font = FontLoader('Vazirmatn');
      for (final weight in ['Regular', 'Medium', 'Bold', 'ExtraBold']) {
        font.addFont(rootBundle.load('assets/fonts/Vazirmatn-$weight.ttf'));
      }
      await font.load();
      final icons = FontLoader('MaterialIcons')..addFont(rootBundle.load('fonts/MaterialIcons-Regular.otf'));
      await icons.load();
      await EasyLocalization.ensureInitialized();
      Api.instance.client = MockClient((request) async => reply(request));
      await Api.instance.load();
    });

    final boundary = GlobalKey();
    await tester.runAsync(() async {
      await tester.pumpWidget(RepaintBoundary(
        key: boundary,
        child: EasyLocalization(
          supportedLocales: const [Locale('ckb'), Locale('ar'), Locale('en')],
          path: 'assets/translations',
          fallbackLocale: const Locale('ckb'),
          startLocale: const Locale('ckb'),
          child: const MyApp(),
        ),
      ));
      await Future<void>.delayed(const Duration(milliseconds: 500));
    });

    Future<void> settle() async {
      for (var i = 0; i < 8; i++) {
        await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 30)));
        await tester.pump(const Duration(milliseconds: 100));
      }
    }

    // وێنەی شاشەکان تەنها ئەگەر SCREENSHOTS دانرابێت پاشەکەوت دەکرێن
    Future<void> shot(String name) async {
      final folder = Platform.environment['SCREENSHOTS'];
      if (folder == null) return;
      await tester.runAsync(() async {
        final image =
            await (boundary.currentContext!.findRenderObject()! as RenderRepaintBoundary).toImage(pixelRatio: 1);
        final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
        await Directory(folder).create(recursive: true);
        await File('$folder/$name.png').writeAsBytes(bytes!.buffer.asUint8List());
      });
    }

    await settle();
    await shot('1-login');
    await tester.enterText(find.byType(TextField).at(0), 'a@example.com');
    await tester.enterText(find.byType(TextField).at(1), 'password');
    await tester.tap(find.byType(ElevatedButton));
    await settle();

    expect(find.text('1,250,000 دینار'), findsWidgets);
    await shot('2-orders');

    for (final (name, tab, text) in [
      ('3-menu', 1, 'کاپۆچینۆ'),
      ('4-tables', 2, 'مێزی 3'),
      ('5-sales', 3, '12,650,000 دینار'),
    ]) {
      await tester.tap(find.byKey(ValueKey('nav-$tab')));
      await settle();
      expect(find.text(text), findsWidgets);
      await shot(name);
    }

    // فۆڕمی زیادکردن
    await tester.tap(find.byKey(const ValueKey('nav-1')));
    await settle();
    await tester.tap(find.byIcon(Icons.add_rounded));
    await settle();
    await shot('6-add');
    await tester.tapAt(const Offset(20, 20));
    await settle();

    // شاشەی پان (تابلێت و Chrome)
    tester.view.physicalSize = const Size(2400, 1500);
    await settle();
    for (final tab in [0, 1, 2, 3]) {
      await tester.tap(find.byKey(ValueKey('nav-$tab')));
      await settle();
      await shot('wide-$tab');
    }
    // مۆبایلی بچووک
    tester.view.physicalSize = const Size(640, 1136);
    await settle();
    for (final tab in [0, 1, 2, 3]) {
      await tester.tap(find.byKey(ValueKey('nav-$tab')));
      await settle();
      await shot('small-$tab');
    }
    tester.view.physicalSize = const Size(780, 1600);
    await settle();

    await tester.tap(find.byKey(const ValueKey('nav-0')));
    await settle();
    await tester.tap(find.byIcon(Icons.check_rounded));
    await settle();
    expect(completed, ['/api/admin/orders/1/complete']);
    expect(find.text('1,250,000 دینار'), findsNothing);

    await tester.pumpWidget(const SizedBox());
    debugDisableShadows = true;
  });
}
