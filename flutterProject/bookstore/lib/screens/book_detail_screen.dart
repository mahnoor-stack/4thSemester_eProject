import 'package:bookstore/providers/book_provider.dart';
import 'package:bookstore/providers/cart_provider.dart';
import 'package:bookstore/providers/wishlist_provider.dart';
import 'package:bookstore/widgets/reviews_section.dart';
import 'package:bookstore/widgets/star_row.dart';
import 'package:flutter/material.dart';
import 'package:bookstore/modals/book.dart';
import 'package:bookstore/theme/app_textstyle.dart';
import 'package:bookstore/theme/app_colors.dart';
import 'package:bookstore/theme/app_theme.dart';
import 'package:provider/provider.dart';

class BookDetailScreen extends StatelessWidget {
  final Book book;

  const BookDetailScreen({super.key, required this.book});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final String imageUrl = book.cover_image;
    final String price = book.price.toStringAsFixed(0);
    final String pages = book.pages.toString();
    final bool outOfStock = book.stock == 0;

    final String fullUploadTime = book.created_at.toString();
    final String uploadDate = fullUploadTime.contains(" ")
        ? fullUploadTime.split(" ")[0]
        : fullUploadTime;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Book Details",
          style: AppTextStyles.heading2(context).copyWith(fontSize: 20),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
        elevation: 0,
        backgroundColor: Colors.transparent,
        actions: [
          // Heart: rebuilds by itself whenever the wishlist changes
          Consumer<WishlistProvider>(
            builder: (context, wp, _) {
              final saved = wp.isWishlisted(book.book_id);
              return IconButton(
                tooltip: saved ? "Remove from wishlist" : "Add to wishlist",
                icon: Icon(
                  saved
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: saved ? AppColors.danger : theme.colorScheme.onSurface,
                ),
                onPressed: () => wp.toggle(book, context),
              );
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  height: 300,
                  width: 200,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: AppTheme.boxShadow(context),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.error, color: Colors.red, size: 50),
                  ),
                ),
              ),
              const SizedBox(height: 24),

              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      book.book_title,
                      style: AppTextStyles.heading2(
                        context,
                      ).copyWith(fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    "Rs.$price",
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 6),

              Text(
                "By ${book.author}",
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.onSurface.withOpacity(0.6),
                ),
              ),
              const SizedBox(height: 8),

              // Live rating: look the book up in BookProvider on every rebuild, so the stars
              // change as soon as a review is added (our own `book` is only a frozen copy).
              Consumer<BookProvider>(
                builder: (context, bp, _) {
                  final live = bp.books.firstWhere(
                    (b) => b.book_id == book.book_id,
                    orElse: () => book,
                  );
                  if (live.review_count == 0) return const SizedBox.shrink();
                  return Row(
                    children: [
                      StarRow(rating: live.avg_rating, size: 20),
                      const SizedBox(width: 8),
                      Text(
                        "${live.avg_rating.toStringAsFixed(1)} (${live.review_count})",
                        style: AppTextStyles.bodyMuted(context),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 12),

              Wrap(
                spacing: 10,
                runSpacing: 8,
                children: [
                  _chip(theme.colorScheme.primary, book.category),
                  if (book.genre.isNotEmpty)
                    _chip(AppColors.primaryBlue, book.genre),
                  if (book.display_tag.isNotEmpty &&
                      book.display_tag != 'Standard')
                    _chip(AppColors.danger, book.display_tag.toUpperCase()),
                ],
              ),
              const Divider(height: 32, thickness: 1),

              Text(
                "Book Specifications",
                style: AppTextStyles.heading2(context).copyWith(fontSize: 18),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 3.0,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                children: [
                  _buildSpecItem(
                    context,
                    Icons.menu_book_rounded,
                    "Pages",
                    "$pages pages",
                  ),
                  _buildSpecItem(
                    context,
                    Icons.inventory_2_outlined,
                    "Availability",
                    outOfStock ? "Out of Stock" : "${book.stock} Left",
                    textColor: outOfStock ? AppColors.danger : null,
                  ),
                  _buildSpecItem(
                    context,
                    Icons.check_circle_outline_rounded,
                    "Status",
                    book.status,
                  ),
                  _buildSpecItem(
                    context,
                    Icons.calendar_today_rounded,
                    "Published",
                    uploadDate,
                  ),
                ],
              ),
              const Divider(height: 32, thickness: 1),

              Text(
                "Description",
                style: AppTextStyles.heading2(context).copyWith(fontSize: 18),
              ),
              const SizedBox(height: 8),
              Text(
                book.description,
                style: AppTextStyles.bodyMain(context).copyWith(
                  height: 1.5,
                  color: theme.colorScheme.onSurface.withOpacity(0.8),
                ),
              ),
              const Divider(height: 32, thickness: 1),

              // NEW: ratings & reviews
              ReviewsSection(bookId: book.book_id),
              const SizedBox(height: 100),
            ],
          ),
        ),
      ),

      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surface,
          boxShadow: AppTheme.boxShadow(context),
        ),
        child: SafeArea(
          child: ElevatedButton(
            onPressed: outOfStock
                ? null
                : () => Provider.of<CartProvider>(
                    context,
                    listen: false,
                  ).addToCart(book, context),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.primary,
              foregroundColor: theme.colorScheme.onPrimary,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              outOfStock ? "Out of Stock" : "Add to Cart",
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
            ),
          ),
        ),
      ),
    );
  }

  Widget _chip(Color color, String text) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildSpecItem(
    BuildContext context,
    IconData icon,
    String label,
    String value, {
    Color? textColor,
  }) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: theme.colorScheme.onSurface.withOpacity(0.03),
        borderRadius: BorderRadius.circular(12),
        border: AppTheme.boxBorder(context),
      ),
      child: Row(
        children: [
          Icon(
            icon,
            size: 22,
            color: theme.colorScheme.primary.withOpacity(0.8),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: AppTextStyles.caption(context).copyWith(fontSize: 11),
                ),
                Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.bodyMain(
                    context,
                  ).copyWith(fontSize: 13, color: textColor),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
