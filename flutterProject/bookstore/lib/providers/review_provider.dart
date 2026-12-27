// Loads the reviews of ONE book at a time (the book currently open), adds reviews, likes.
import 'package:bookstore/modals/review.dart';
import 'package:bookstore/services/api_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class ReviewProvider extends ChangeNotifier {
  List<Review> _reviews = [];
  double _average = 0;
  int _count = 0;
  bool _isLoading = false;
  int? _bookId;

  List<Review> get reviews => _reviews;
  double get average => _average;
  int get count => _count;
  bool get isLoading => _isLoading;
  Review? get myReview {
    for (final r in _reviews) {
      if (r.isMine) return r;
    }
    return null;
  }

  Future<void> load(int bookId) async {
    _bookId = bookId;
    _isLoading = true;
    _reviews = [];
    notifyListeners();
    final uid = FirebaseAuth.instance.currentUser?.uid ?? '';
    final res = await ApiService.get('review_fetch.php', {
      'book_id': '$bookId',
      'uid': uid,
    });
    if (res['success'] == true) {
      _reviews = (res['reviews'] as List)
          .map((e) => Review.fromJson(Map<String, dynamic>.from(e)))
          .toList();
      _average = double.tryParse(res['average'].toString()) ?? 0;
      _count = int.tryParse(res['count'].toString()) ?? 0;
    }
    _isLoading = false;
    notifyListeners();
  }

  /// Returns null on success, otherwise an error message.
  Future<String?> addReview(int bookId, int rating, String comment) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return 'Please sign in first.';

    // Use the name from the profile (Firestore), fall back to the Firebase name.
    String name = user.displayName ?? 'Reader';
    try {
      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .get();
      final n = doc.data()?['name']?.toString() ?? '';
      if (n.isNotEmpty) name = n;
    } catch (_) {}

    final res = await ApiService.post('review_add.php', {
      'uid': user.uid,
      'book_id': bookId,
      'user_name': name,
      'rating': rating,
      'comment': comment,
    });
    if (res['success'] == true) {
      await load(bookId);
      return null;
    }
    return res['message']?.toString() ?? 'Could not save your review.';
  }

  Future<void> toggleLike(Review review) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;
    // instant UI update, then tell the server
    review.likedByMe = !review.likedByMe;
    review.likeCount += review.likedByMe ? 1 : -1;
    notifyListeners();
    final res = await ApiService.post('review_like.php', {
      'uid': uid,
      'review_id': review.reviewId,
    });
    if (res['success'] != true && _bookId != null) await load(_bookId!);
  }
}
