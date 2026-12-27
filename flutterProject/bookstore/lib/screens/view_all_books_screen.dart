import 'package:bookstore/modals/book.dart';
import 'package:bookstore/providers/wishlist_provider.dart';
import 'package:bookstore/screens/book_detail_screen.dart';
import 'package:bookstore/theme/app_colors.dart';
import 'package:bookstore/theme/app_textstyle.dart';
import 'package:bookstore/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ViewAllBooksScreen extends StatelessWidget {
  final String title;
  final List<Book> books;

  const ViewAllBooksScreen({
    super.key,
    required this.title,
    required this.books,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          title,
          style: AppTextStyles.heading2(context).copyWith(fontSize: 20),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SafeArea(
        child: books.isEmpty
            ? Center(
                child: Text(
                  "No books available in this section",
                  style: AppTextStyles.bodyMuted(
                    context,
                  ).copyWith(fontStyle: FontStyle.italic),
                ),
              )
            : GridView.builder(
                padding: const EdgeInsets.all(16.0),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 3,
                  crossAxisSpacing: 16.0,
                  mainAxisSpacing: 20.0,
                  childAspectRatio: 0.60,
                ),
                itemCount: books.length,
                itemBuilder: (context, index) {
                  final bookItem = books[index];
                  return GestureDetector(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => BookDetailScreen(book: bookItem),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Stack(
                            children: [
                              Container(
                                width: double.infinity,
                                height: double.infinity,
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surface,
                                  borderRadius: BorderRadius.circular(16),
                                  border: AppTheme.boxBorder(context),
                                  boxShadow: AppTheme.boxShadow(context),
                                ),
                                clipBehavior: Clip.antiAlias,
                                child: Image.network(
                                  bookItem.cover_image,
                                  fit: BoxFit.cover,
                                  errorBuilder: (context, error, stackTrace) =>
                                      const Icon(
                                        Icons.error,
                                        color: Colors.red,
                                      ),
                                ),
                              ),
                              // Heart in the top-right corner of the cover
                              Positioned(
                                top: 4,
                                right: 4,
                                child: Consumer<WishlistProvider>(
                                  builder: (context, wp, _) {
                                    final saved = wp.isWishlisted(
                                      bookItem.book_id,
                                    );
                                    return GestureDetector(
                                      onTap: () => wp.toggle(bookItem, context),
                                      child: Container(
                                        padding: const EdgeInsets.all(4),
                                        decoration: BoxDecoration(
                                          color: theme.colorScheme.surface
                                              .withOpacity(0.9),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          saved
                                              ? Icons.favorite_rounded
                                              : Icons.favorite_border_rounded,
                                          size: 18,
                                          color: saved
                                              ? AppColors.danger
                                              : theme.colorScheme.secondary,
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          bookItem.book_title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTextStyles.bodyMain(context),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          bookItem.author,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            color: theme.colorScheme.primary,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }
}
