import 'dart:convert';
import 'package:bookstore/config/api_config.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:bookstore/modals/book.dart';
import 'package:bookstore/modals/category.dart';

enum SortOption { relevance, newest, priceLow, priceHigh, popular, topRated }

class BookProvider extends ChangeNotifier {
  int? _selectedCategoryId;
  String? _selectedGenre;
  String? _selectedAuthor;
  SortOption _sort = SortOption.relevance;
  List<Book> _books = [];
  List<Category> _categories = [];
  bool _isLoading = false;
  String _searchQuery = "";

  int? get selectedCategoryId => _selectedCategoryId;
  String? get selectedGenre => _selectedGenre;
  String? get selectedAuthor => _selectedAuthor;
  SortOption get sort => _sort;
  List<Book> get books => _books;
  bool get isLoading => _isLoading;
  String get searchQuery => _searchQuery;
  List<Category> get categories => _categories;

  /// All different genres / authors in the catalog (for the filter sheet).
  List<String> get genres =>
      (_books
          .map((b) => b.genre.trim())
          .where((g) => g.isNotEmpty)
          .toSet()
          .toList()
        ..sort());
  List<String> get authors =>
      (_books
          .map((b) => b.author.trim())
          .where((a) => a.isNotEmpty)
          .toSet()
          .toList()
        ..sort());

  bool get hasActiveFilters =>
      _selectedGenre != null ||
      _selectedAuthor != null ||
      _sort != SortOption.relevance;

  // Search Query
  void setSearchQuery(String query) {
    _searchQuery = query.trim().toLowerCase();
    notifyListeners();
  }

  // Change selected category and notify listeners
  void setCategory(int? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }

  void setGenre(String? genre) {
    _selectedGenre = genre;
    notifyListeners();
  }

  void setAuthor(String? authors) {
    _selectedAuthor = authors;
    notifyListeners();
  }

  void setSort(SortOption option) {
    _sort = option;
    notifyListeners();
  }

  void clearFilters() {
    _selectedGenre = null;
    _selectedAuthor = null;
    _sort = SortOption.relevance;
    notifyListeners();
  }
  
   /// Called after a review is added/loaded. Replaces ONE book in the list with a copy that has
  /// the fresh rating, so "Top rated" sorting and the stars update without re-downloading everything.
  void updateBookRating(int bookId, double avg, int count) {
    final i = _books.indexWhere((b) => b.book_id == bookId);
    if (i == -1) return; // book not in the list
    final old = _books[i];
    if (old.avg_rating == avg && old.review_count == count) return; // nothing changed -> no rebuild
    _books[i] = old.copyWith(avg_rating: avg, review_count: count);
    notifyListeners();
  }
  
  // Fetch books from PHP backend API
  Future<void> fetchBooks() async {
    _isLoading = true;
    notifyListeners();

    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.api}/book_fetch.php'),
      );
      if (response.statusCode == 200) {
        final List<dynamic> rawList = jsonDecode(response.body);
        _books = rawList.map((json) => Book.fromJson(json)).toList();
      }
    } catch (e) {
      debugPrint("Error fetching books: $e");
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Filter books by category and search query
  List<Book> getFilteredBooks(List<Book> inputList) {
    final query = _searchQuery.toLowerCase().trim();

    final result = inputList.where((book) {
      final matchesCategory =
          _selectedCategoryId == null ||
          book.category_id == _selectedCategoryId;
      final matchesGenre =
          _selectedGenre == null || book.genre.trim() == _selectedGenre;
      final matchesAuthor =
          _selectedAuthor == null || book.author.trim() == _selectedAuthor;
      final matchesSearch =
          query.isEmpty ||
          book.book_title.toLowerCase().contains(query) ||
          book.author.toLowerCase().contains(query) ||
          book.genre.toLowerCase().contains(query);
      return matchesCategory && matchesGenre && matchesAuthor && matchesSearch;
    }).toList();

    switch (_sort) {
      case SortOption.newest:
        result.sort((a, b) => b.createdDate.compareTo(a.createdDate));
        break;
      case SortOption.priceLow:
        result.sort((a, b) => a.price.compareTo(b.price));
        break;
      case SortOption.priceHigh:
        result.sort((a, b) => b.price.compareTo(a.price));
        break;
      case SortOption.popular:
        result.sort((a, b) => b.sold_count.compareTo(a.sold_count));
        break;
      case SortOption.topRated:
        result.sort((a, b) => b.avg_rating.compareTo(a.avg_rating));
        break;
      case SortOption.relevance:
        break; // keep server order
    }
    return result;
  }

  Future<void> fetchCategories() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.api}/category_fetch.php'),
      );

      if (response.statusCode == 200) {
        final List<dynamic> rawCategories = jsonDecode(response.body);

        _categories = rawCategories
            .map((json) => Category.fromJson(json))
            .toList();
      } else {
        debugPrint("Category API Error: ${response.statusCode}");
      }
    } catch (e) {
      debugPrint("Error fetching categories: $e");
    } finally {
      notifyListeners();
    }
  }
}
