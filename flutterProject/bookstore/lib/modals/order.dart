// An order the customer placed, plus the books inside it. (All orders are Cash on Delivery.)
import 'package:bookstore/config/api_config.dart';

class OrderItem {
  final int bookId;
  final String title;
  final double price;
  final int quantity;
  final String coverImage;

  OrderItem({
    required this.bookId,
    required this.title,
    required this.price,
    required this.quantity,
    required this.coverImage,
  });

  factory OrderItem.fromJson(Map<String, dynamic> j) => OrderItem(
    bookId: int.tryParse(j['book_id'].toString()) ?? 0,
    title: j['book_title']?.toString() ?? '',
    price: double.tryParse(j['price'].toString()) ?? 0,
    quantity: int.tryParse(j['quantity'].toString()) ?? 1,
    coverImage: ApiConfig.imageUrl(j['cover_image']?.toString() ?? ''),
  );
}

class BookOrder {
  final int orderId;
  final String status; // Pending, Processing, Shipped, Delivered, Cancelled
  final double totalAmount;
  final String paymentStatus; // Unpaid (until delivered) or Paid
  final String phone;
  final String shippingAddress;
  final String createdAt;
  final List<OrderItem> items;

  /// The 4 steps shown in the tracking timeline.
  static const List<String> steps = [
    'Pending',
    'Processing',
    'Shipped',
    'Delivered',
  ];

  BookOrder({
    required this.orderId,
    required this.status,
    required this.totalAmount,
    required this.paymentStatus,
    required this.phone,
    required this.shippingAddress,
    required this.createdAt,
    required this.items,
  });

  int get stepIndex => steps.indexOf(status); // -1 when cancelled
  bool get isCancelled => status == 'Cancelled';
  bool get canCancel => status == 'Pending';
  int get totalCopies => items.fold(0, (sum, i) => sum + i.quantity);
  String get dateOnly =>
      createdAt.contains(' ') ? createdAt.split(' ')[0] : createdAt;

  factory BookOrder.fromJson(Map<String, dynamic> j) => BookOrder(
    orderId: int.tryParse(j['order_id'].toString()) ?? 0,
    status: j['status']?.toString() ?? 'Pending',
    totalAmount: double.tryParse(j['total_amount'].toString()) ?? 0,
    paymentStatus: j['payment_status']?.toString() ?? 'Unpaid',
    phone: j['phone']?.toString() ?? '',
    shippingAddress: j['shipping_address']?.toString() ?? '',
    createdAt: j['created_at']?.toString() ?? '',
    items: ((j['items'] as List?) ?? [])
        .map((e) => OrderItem.fromJson(Map<String, dynamic>.from(e)))
        .toList(),
  );
}
