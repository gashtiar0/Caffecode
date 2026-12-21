class OrderItem {
  final String? productName;
  final int quantity;
  final double price;

  OrderItem({required this.productName, required this.quantity, required this.price});

  factory OrderItem.fromJson(Map<String, dynamic> json) => OrderItem(
        productName: json['product']?['name']?.toString(),
        quantity: json['quantity'] ?? 1,
        price: double.parse(json['price'].toString()),
      );
}

class CafeOrder {
  final int id;
  final String tableNumber;
  final double totalPrice;
  final String status;
  final String? note;
  final DateTime? createdAt;
  final List<OrderItem> items;

  CafeOrder({
    required this.id,
    required this.tableNumber,
    required this.totalPrice,
    required this.status,
    this.note,
    this.createdAt,
    required this.items,
  });

  factory CafeOrder.fromJson(Map<String, dynamic> json) => CafeOrder(
        id: json['id'],
        tableNumber: json['table']?['table_number']?.toString() ?? '?',
        totalPrice: double.parse(json['total_price'].toString()),
        status: json['status'],
        note: json['note']?.toString(),
        createdAt: DateTime.tryParse(json['created_at']?.toString() ?? '')?.toLocal(),
        items: (json['items'] as List? ?? []).map((i) => OrderItem.fromJson(i)).toList(),
      );
}
