// Places orders and loads order history. Orders live in MySQL (tables orders + order_items).
import 'dart:async';
import 'package:bookstore/modals/order.dart';
import 'package:bookstore/services/api_service.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class OrderProvider extends ChangeNotifier {
  List<BookOrder> _orders = [];
  bool _isLoading = false;
  StreamSubscription<User?>? _authSub;

  List<BookOrder> get orders => _orders;
  bool get isLoading => _isLoading;

  OrderProvider() {
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user == null) {
        _orders = [];
        notifyListeners();
      }
    });
  }

  Future<void> fetchOrders() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    _isLoading = true;
    notifyListeners();
    final res = await ApiService.get('order_fetch.php', {'uid': uid});
    if (res['success'] == true) {
      _orders = (res['orders'] as List)
          .map((e) => BookOrder.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    _isLoading = false;
    notifyListeners();
  }

  /// Returns null when it worked, otherwise a readable error message.
  Future<String?> placeOrder({
    required String name,
    required String phone,
    required String address,
    required List<Map<String, dynamic>> cartItems,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return 'Please sign in first.';

    final res = await ApiService.post('place_order.php', {
      'uid': uid,
      'name': name,
      'phone': phone,
      'address': address,
      // Only ids + quantities are sent. The SERVER looks up the real prices.
      'items': cartItems
          .map((i) => {'book_id': i['book_id'], 'quantity': i['quantity']})
          .toList(),
    });

    if (res['success'] == true) {
      await fetchOrders();
      return null;
    }
    return res['message']?.toString() ?? 'Could not place your order.';
  }

  Future<String?> cancelOrder(int orderId) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return 'Please sign in first.';
    final res = await ApiService.post('order_cancel.php', {
      'uid': uid,
      'order_id': orderId,
    });
    if (res['success'] == true) {
      await fetchOrders();
      return null;
    }
    return res['message']?.toString() ?? 'Could not cancel the order.';
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
