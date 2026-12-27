import 'package:bookstore/config/api_config.dart';

class Book {
  final int book_id;
  final String book_title;
  final String author;
  final String genre;
  final String category;
  final String description;
  final double price;
  final int stock;
  final String cover_image;
  final int pages;
  final String display_tag;
  final String status;
  final String created_at;
  final int category_id;
  final int sold_count; // how many copies were sold (popularity)
  final double avg_rating; // 0 - 5
  final int review_count;

  Book({
    required this.book_id,
    required this.book_title,
    required this.author,
    required this.genre,
    required this.category,
    required this.description,
    required this.price,
    required this.stock,
    required this.cover_image,
    required this.pages,
    required this.display_tag,
    required this.status,
    required this.created_at,
    required this.category_id,
    this.sold_count = 0,
    this.avg_rating = 0,
    this.review_count = 0,
  });

    /// Returns a COPY of this book with a new rating. (Fields are final, so we can't
  /// change them; we make a fresh Book instead.)
  Book copyWith({double? avg_rating, int? review_count}) => Book(
    book_id: book_id,
    book_title: book_title,
    author: author,
    genre: genre,
    category: category,
    description: description,
    price: price,
    stock: stock,
    cover_image: cover_image,
    pages: pages,
    display_tag: display_tag,
    status: status,
    created_at: created_at,
    category_id: category_id,
    sold_count: sold_count,
    avg_rating: avg_rating ?? this.avg_rating,
    review_count: review_count ?? this.review_count,
  );

  /// Used for "Newest first" sorting.
  DateTime get createdDate => DateTime.tryParse(created_at) ?? DateTime(2000);

  // Convert a JSON Map into a Book Object
  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      book_id: int.tryParse(json['book_id'].toString()) ?? 0,
      book_title: json['book_title']?.toString() ?? '',
      author: (json['author']?.toString() ?? '').trim(),
      genre: json['genre']?.toString() ?? '',
      category: json['category_name']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      price: double.tryParse(json['price'].toString()) ?? 0.0,
      stock: int.tryParse(json['stock'].toString()) ?? 0,
      cover_image: ApiConfig.imageUrl(json['cover_image']?.toString() ?? ''),
      pages: int.tryParse(json['pages'].toString()) ?? 0,
      display_tag: json['display_tag']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      created_at: json['created_at']?.toString() ?? '',
      category_id: int.tryParse(json['category_id'].toString()) ?? 0,
      sold_count: int.tryParse(json['sold_count'].toString()) ?? 0,
      avg_rating: double.tryParse(json['avg_rating'].toString()) ?? 0.0,
      review_count: int.tryParse(json['review_count'].toString()) ?? 0,
    );
  }
}
