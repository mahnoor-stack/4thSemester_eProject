// "Wishlist" tab: books the user hearted. Tap = open detail, heart = remove, button = add to cart.
import 'package:bookstore/providers/cart_provider.dart';
import 'package:bookstore/providers/wishlist_provider.dart';
import 'package:bookstore/screens/book_detail_screen.dart';
import 'package:bookstore/theme/app_colors.dart';
import 'package:bookstore/theme/app_textstyle.dart';
import 'package:bookstore/theme/app_theme.dart';
import 'package:bookstore/widgets/bottombar.dart';
import 'package:bookstore/widgets/star_row.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class WishlistScreen extends StatefulWidget {
  const WishlistScreen({super.key});

  @override
  State<WishlistScreen> createState() => _WishlistScreenState();
}

class _WishlistScreenState extends State<WishlistScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<WishlistProvider>().fetchWishlist();
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("My Wishlist"),
        centerTitle: true,
        automaticallyImplyLeading: false,
      ),
      body: Consumer<WishlistProvider>(
        builder: (context, wp, _) {
          if (wp.isLoading && wp.books.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (wp.books.isEmpty) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.favorite_border_rounded,
                    size: 72,
                    color: theme.colorScheme.secondary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    "Your wishlist is empty",
                    style: AppTextStyles.heading2(context),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Tap the heart on a book to save it here.",
                    style: AppTextStyles.bodyMuted(context),
                  ),
                ],
              ),
            );
          }
          return RefreshIndicator(
            onRefresh: wp.fetchWishlist,
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: wp.books.length,
              itemBuilder: (context, i) {
                final book = wp.books[i];
                final outOfStock = book.stock == 0;
                return GestureDetector(
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BookDetailScreen(book: book),
                    ),
                  ),
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 14),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: AppTheme.boxBorder(context),
                    ),
                    child: Row(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.network(
                            book.cover_image,
                            width: 70,
                            height: 100,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => const SizedBox(
                              width: 70,
                              height: 100,
                              child: Icon(Icons.book),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                book.book_title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.bodyMain(context),
                              ),
                              Text(
                                book.author,
                                style: AppTextStyles.bodyMuted(context),
                              ),
                              const SizedBox(height: 4),
                              if (book.review_count > 0)
                                StarRow(rating: book.avg_rating, size: 16),
                              const SizedBox(height: 4),
                              Text(
                                "Rs.${book.price.toStringAsFixed(0)}",
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                              const SizedBox(height: 6),
                              SizedBox(
                                height: 34,
                                child: ElevatedButton.icon(
                                  onPressed: outOfStock
                                      ? null
                                      : () => context
                                            .read<CartProvider>()
                                            .addToCart(
                                              book,
                                              context,
                                              popAfterAdd: false,
                                            ),
                                  icon: const Icon(
                                    Icons.add_shopping_cart,
                                    size: 16,
                                  ),
                                  label: Text(
                                    outOfStock ? "Out of stock" : "Add to cart",
                                    style: const TextStyle(fontSize: 12),
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: theme.colorScheme.primary,
                                    foregroundColor:
                                        theme.colorScheme.onPrimary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.favorite_rounded,
                            color: AppColors.danger,
                          ),
                          onPressed: () => wp.toggle(book, context),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          );
        },
      ),
      bottomNavigationBar: const BottomBar(currentIndex: 1),
    );
  }
}
