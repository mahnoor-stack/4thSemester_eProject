import 'dart:async';
import 'package:bookstore/widgets/auth_guard_sheet.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:bookstore/modals/book.dart';

class CartProvider extends ChangeNotifier {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  StreamSubscription<QuerySnapshot<Map<String, dynamic>>>? _cartSubscription;
  StreamSubscription<User?>? _authSubscription;

  List<Map<String, dynamic>> _cartItems = [];
  int _unreadCount = 0;

  List<Map<String, dynamic>> get items => _cartItems;
  int get unreadCount => _unreadCount;

  /// Sum of price x quantity for every item.
  double get totalPrice => _cartItems.fold(0.0, (sum, item) {
    final price = (item['price'] as num?)?.toDouble() ?? 0;
    final qty = (item['quantity'] as num?)?.toInt() ?? 1;
    return sum + price * qty;
  });

  /// Total number of copies (e.g. 2 + 1 = 3).
  int get totalCopies => _cartItems.fold(
    0,
    (sum, item) => sum + ((item['quantity'] as num?)?.toInt() ?? 1),
  );

  CartProvider() {
    // Re-listen to cart whenever user changes (Login/Logout)
    _authSubscription = _auth.authStateChanges().listen((user) {
      if (user != null) {
        _listenToUserCart(user.uid);
      } else {
        _cartSubscription?.cancel();
        _cartItems = [];
        _unreadCount = 0;
        notifyListeners();
      }
    });
  }

  CollectionReference<Map<String, dynamic>>? get _cartRef {
    final user = _auth.currentUser;
    if (user == null) return null;
    return _db.collection('users').doc(user.uid).collection('cart');
  }

  // Stream current user's cart items from Firestore
  void _listenToUserCart(String uid) {
    // Cancel the previous user's cart listener
    _cartSubscription?.cancel();
    // Listen to the current user's cart
    _cartSubscription = _db
        .collection('users')
        .doc(uid)
        .collection('cart')
        .snapshots()
        .listen(
          (snapshot) {
            // Check if snapshot contains documents safely
            _cartItems = snapshot.docs.map((doc) => doc.data()).toList();
            notifyListeners();
          },
          onError: (error) {
            debugPrint("Cart Listener Error: $error");
            _cartItems = [];
            notifyListeners();
          },
        );
  }

  /// [popAfterAdd] = true  -> goes back after adding (used on Book Detail)
  /// [popAfterAdd] = false -> stays on the screen
  // Add Book to Logged-in User's Cart
  Future<void> addToCart(
    Book book,
    BuildContext context, {
    bool popAfterAdd = true,
  }) async {
    final user = _auth.currentUser;

    if (user == null) {
      AuthGuardSheet.show(context);
      return;
    }

    try {
      final cartDocRef = _cartRef!.doc(book.book_id.toString());

      final docSnapshot = await cartDocRef.get();

      if (docSnapshot.exists) {
        // If book already in cart, increment quantity
        await cartDocRef.update({'quantity': FieldValue.increment(1)});
      } else {
        // Save full book details for current user
        await cartDocRef.set({
          'book_id': book.book_id,
          'title': book.book_title,
          'author': book.author,
          'cover_image': book.cover_image,
          'price': book.price,
          'quantity': 1,
        });
      }

      _unreadCount++;
      notifyListeners();

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("${book.book_title} added to your cart!")),
        );
        // Go back to the previous screen
        if (popAfterAdd) Navigator.pop(context);
      }
    } catch (e) {
      debugPrint("Add to Cart Error: $e");

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Failed to add book to cart. Please try again."),
          ),
        );
      }
    }
  }

  /// "+" button in the cart.
  Future<void> increaseQuantity(String bookId) async {
    try {
      await _cartRef?.doc(bookId).update({'quantity': FieldValue.increment(1)});
    } catch (e) {
      debugPrint("Increase Error: $e");
    }
  }

  /// "-" button. If the quantity is already 1 the item is removed.
  Future<void> decreaseQuantity(String bookId, int currentQty) async {
    if (currentQty <= 1) {
      await removeFromCart(bookId);
      return;
    }
    try {
      await _cartRef?.doc(bookId).update({
        'quantity': FieldValue.increment(-1),
      });
    } catch (e) {
      debugPrint("Decrease Error: $e");
    }
  }

  // Reset Notification Badge Count
  void clearUnreadBadge() {
    if (_unreadCount > 0) {
      _unreadCount = 0;
      notifyListeners();
    }
  }

  // Remove Item from Current User's Cart
  Future<void> removeFromCart(String bookId) async {
    final user = _auth.currentUser;
    if (user == null) {
      return;
    }
    try {
      await _cartRef!.doc(bookId).delete();
    } catch (e) {
      debugPrint("Remove from Cart Error: $e");
    }
  }

  /// Empties the whole cart (called after an order is placed successfully).
  Future<void> clearCart() async {
    final ref = _cartRef;
    if (ref == null) return;
    try {
      final snap = await ref.get();
      final batch = _db.batch();
      for (final doc in snap.docs) {
        batch.delete(doc.reference);
      }
      await batch.commit();
    } catch (e) {
      debugPrint("Clear Cart Error: $e");
    }
  }

  @override
  void dispose() {
    _cartSubscription?.cancel();
    _authSubscription?.cancel();
    super.dispose();
  }
}
