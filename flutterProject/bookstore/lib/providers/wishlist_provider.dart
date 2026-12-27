// Keeps the heart state. Data lives in MySQL (table "wishlist"), identified by the Firebase UID.
import 'dart:async';
import 'package:bookstore/modals/book.dart';
import 'package:bookstore/services/api_service.dart';
import 'package:bookstore/widgets/auth_guard_sheet.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class WishlistProvider extends ChangeNotifier {
  List<Book> _books = [];
  bool _isLoading = false;
  StreamSubscription<User?>? _authSub;

  List<Book> get books => _books;
  bool get isLoading => _isLoading;

  WishlistProvider() {
    // Load when someone logs in, clear when they log out.
    _authSub = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        fetchWishlist();
      } else {
        _books = [];
        notifyListeners();
      }
    });
  }

  bool isWishlisted(int bookId) => _books.any((b) => b.book_id == bookId);

  Future<void> fetchWishlist() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    _isLoading = true;
    notifyListeners();
    final res = await ApiService.get('wishlist_fetch.php', {'uid': uid});
    if (res['success'] == true) {
      _books = (res['books'] as List)
          .map((e) => Book.fromJson(Map<String, dynamic>.from(e)))
          .toList();
    }
    _isLoading = false;
    notifyListeners();
  }

  /// Tap the heart. Guests see the "please sign in" sheet.
  Future<void> toggle(Book book, BuildContext context) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) {
      AuthGuardSheet.show(context);
      return;
    }
    // Update the screen immediately (feels fast), then tell the server.
    final wasSaved = isWishlisted(book.book_id);
    if (wasSaved) {
      _books.removeWhere((b) => b.book_id == book.book_id);
    } else {
      _books.insert(0, book);
    }
    notifyListeners();

    final res = await ApiService.post('wishlist_toggle.php', {
      'uid': uid,
      'book_id': book.book_id,
    });
    if (res['success'] != true) {
      await fetchWishlist(); // something failed -> restore the truth from the server
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              res['message']?.toString() ?? 'Could not update wishlist',
            ),
          ),
        );
      }
    }
  }

  @override
  void dispose() {
    _authSub?.cancel();
    super.dispose();
  }
}
