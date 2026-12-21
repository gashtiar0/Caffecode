import 'package:cafe_admin/models.dart';
import 'package:cafe_admin/widgets.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses an order, including one whose product or table is missing', () {
    final order = CafeOrder.fromJson({
      'id': 1,
      'table': null,
      'total_price': '5000.00',
      'status': 'pending',
      'note': null,
      'created_at': null,
      'items': [
        {'product': null, 'quantity': 2, 'price': '2500.00'},
      ],
    });
    expect(order.totalPrice, 5000);
    expect(order.tableNumber, '?');
    expect(order.items.single.productName, isNull);
  });

  test('accepts Kurdish and Arabic digits in prices', () {
    expect(parsePrice('٢٥٠٠'), 2500);
    expect(parsePrice('۲۵۰۰'), 2500);
    expect(parsePrice('2,500'), 2500);
    expect(parsePrice('-1'), isNull);
    expect(parsePrice('abc'), isNull);
  });
}
