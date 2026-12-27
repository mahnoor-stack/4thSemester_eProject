import 'package:bookstore/modals/book.dart';
import 'package:bookstore/providers/book_provider.dart';
import 'package:bookstore/widgets/bottombar.dart';
import 'package:bookstore/widgets/appbar.dart';
import 'package:bookstore/screens/book_detail_screen.dart';
import 'package:bookstore/screens/view_all_books_screen.dart';
import 'package:bookstore/theme/app_colors.dart';
import 'package:bookstore/theme/app_textstyle.dart';
import 'package:bookstore/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:bookstore/widgets/sort_filter_sheet.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // String selectedCategory = "All";
  final TextEditingController _searchController = TextEditingController();
  @override
  void initState() {
    super.initState();
    final provider = Provider.of<BookProvider>(context, listen: false);
    provider
        .fetchBooks(); // This starts the books loading as soon as the app starts!
    provider
        .fetchCategories(); // This starts the categories loading as soon as the app starts!
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final bookProvider = Provider.of<BookProvider>(context, listen: false);

    return Scaffold(
      appBar: Appbar(),
      body:
          //We use the SafeArea widget in Flutter to prevent app
          //content from being blocked by hardware and operating
          //system interfaces.
          SafeArea(
            child: SingleChildScrollView(
              scrollDirection: Axis.vertical,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ========================================================
                  // THE SEARCH BAR
                  // ========================================================
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16.0,
                      vertical: 12.0,
                    ),
                    child: Row(
                      children: [
                        // 1. The Rounded Text Input Container
                        Expanded(
                          child: Container(
                            height: 48,
                            decoration: BoxDecoration(
                              // Soft background using your theme colors
                              color: theme.colorScheme.surface,

                              borderRadius: BorderRadius.circular(
                                24,
                              ), // Makes it pill-shaped
                              border: Border.all(
                                color: theme.colorScheme.secondary,
                                width: 1,
                              ),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 20.0,
                              ),
                              child: TextField(
                                controller: _searchController,
                                style: TextStyle(
                                  color: theme.colorScheme.onSurface,
                                ),
                                onChanged: (value) {
                                  // Live search as user types
                                  bookProvider.setSearchQuery(value);
                                },
                                onSubmitted: (value) {
                                  bookProvider.setSearchQuery(value);
                                },
                                decoration: InputDecoration(
                                  hintText: "Search for books or authors...",
                                  hintStyle: AppTextStyles.caption(context),
                                  border: InputBorder.none, // Removes underline
                                  contentPadding: const EdgeInsets.symmetric(
                                    vertical: 13,
                                  ), // Aligns text centered vertically
                                  // Clear icon button when text is typed
                                  suffixIcon: _searchController.text.isNotEmpty
                                      ? IconButton(
                                          icon: const Icon(
                                            Icons.clear,
                                            size: 18,
                                          ),
                                          onPressed: () {
                                            _searchController.clear();
                                            bookProvider.setSearchQuery("");
                                            setState(() {});
                                          },
                                        )
                                      : null,
                                ),
                              ),
                            ),
                          ),
                        ),

                        const SizedBox(
                          width: 12,
                        ), // Space between the search bar and the buttons
                        // Filter / sort button (turns coral when a filter is active)
                        Consumer<BookProvider>(
                          builder: (context, p, _) => Container(
                            height: 48,
                            width: 48,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: theme.colorScheme.surface,
                              border: Border.all(
                                color: p.hasActiveFilters
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.secondary,
                              ),
                            ),
                            child: IconButton(
                              icon: Icon(
                                Icons.tune_rounded,
                                color: p.hasActiveFilters
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.secondary,
                              ),
                              onPressed: () => SortFilterSheet.show(context),
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        // 2. The Circular Search Button with Glow
                        Container(
                          height: 48,
                          width: 48,
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,    
                            color: theme.colorScheme.primary,

                            boxShadow: [
                              // Soft glow to match your design style!
                              BoxShadow(
                                color: theme.colorScheme.primary.withOpacity(
                                  0.3,
                                ),
                                blurRadius: 8,
                                offset: const Offset(0, 4),
                              ),
                            ],
                          ),
                          child: IconButton(
                            icon: const Icon(
                              Icons.search,
                              color: AppColors.whiteLight,
                              size: 23,
                            ),
                            onPressed: () {
                              // Filter results on explicit button click
                              bookProvider.setSearchQuery(
                                _searchController.text,
                              );
                              FocusScope.of(context).unfocus(); // Hide keyboard
                            },
                          ),
                        ),
                      ],
                    ),
                  ),
                  // ========================================================
                  // CATEGORIES HORIZONTAL SCROLL LIST
                  // ========================================================
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 16.0),
                    child: SingleChildScrollView(
                      scrollDirection:
                          Axis.horizontal, // Enable horizontal scrolling
                      padding: const EdgeInsets.symmetric(horizontal: 16.0),
                      child: Consumer<BookProvider>(
                        builder: (context, provider, child) {
                          return Row(
                            children: [
                              // All category
                              _buildCategoryItem(
                                context,
                                "All",
                                null,
                                Icons.menu_book_rounded,
                                theme,
                                provider,
                              ),

                              // Dynamic categories
                              ...provider.categories.map((category) {
                                return _buildCategoryItem(
                                  context,
                                  category.category_name,
                                  category.category_id,
                                  getCategoryIcon(category.icon_name),
                                  theme,
                                  provider,
                                );
                              }).toList(),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  // ========================================================
                  // BOOKS SECTION
                  // ========================================================
                  Consumer<BookProvider>(
                    builder: (context, provider, child) {
                      final rawBestsellers = provider.books
                          .where(
                            (b) => b.display_tag.toLowerCase() == "bestseller",
                          )
                          .toList();

                      final rawNewArrivals = provider.books
                          .where(
                            (b) => b.display_tag.toLowerCase() == "new arrival",
                          )
                          .toList();

                      final filteredAllBooks = provider.getFilteredBooks(
                        provider.books,
                      );
                      final filteredBestsellers = provider.getFilteredBooks(
                        rawBestsellers,
                      );
                      final filteredNewArrivals = provider.getFilteredBooks(
                        rawNewArrivals,
                      );

                      return Column(
                        children: [
                          _buildBookSection(
                            context: context,
                            sectionTitle: "Explore All Books",
                            theme: theme,
                            book: filteredAllBooks,
                            isLoading: provider.isLoading,
                          ),
                          const SizedBox(height: 24),
                          _buildBookSection(
                            context: context,
                            sectionTitle: "Bestsellers",
                            theme: theme,
                            book: filteredBestsellers,
                            isLoading: provider.isLoading,
                          ),
                          const SizedBox(height: 24),
                          _buildBookSection(
                            context: context,
                            sectionTitle: "New Arrivals",
                            theme: theme,
                            book: filteredNewArrivals,
                            isLoading: provider.isLoading,
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 24),
                  // Other content goes here!
                ],
              ),
            ),
          ),
      bottomNavigationBar: BottomBar(),
    );
  }

  IconData getCategoryIcon(String iconName) {
    switch (iconName) {
      case 'computer':
        return Icons.computer;

      case 'restaurant':
        return Icons.restaurant;

      case 'auto_stories':
        return Icons.auto_stories;

      case 'dark_mode':
        return Icons.dark_mode;

      case 'flight':
        return Icons.flight;

      case 'auto_awesome':
        return Icons.auto_awesome;

      case 'school':
        return Icons.school;

      case 'self_improvement':
        return Icons.self_improvement;

      default:
        return Icons.category_rounded;
    }
  }

  // CATEGORIES LIST
  Widget _buildCategoryItem(
    BuildContext context,
    String label,
    int? categoryId,
    IconData categoryIcon,
    ThemeData theme,
    BookProvider provider,
  ) {
    //Check if this card represents the active selected item
    final bool isActive = provider.selectedCategoryId == categoryId;

    return Padding(
      padding: const EdgeInsets.only(
        right: 20.0,
      ), // Comfortable spacing between items
      child: GestureDetector(
        onTap: () {
          provider.setCategory(categoryId); // Updates Provider without setState
        },
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // 1. Image/circle Container (You can replace the Icon inside with Image.asset)
            Container(
              width: 55,
              height: 55,
              decoration: BoxDecoration(
                // color: isDark ? AppColors.whiteDark : AppColors.whiteLight,
                color: theme.colorScheme.surface,
                border: AppTheme.boxBorder(context),
                boxShadow: AppTheme.boxShadow(context),
                shape: BoxShape
                    .circle, // Rounded circle backdrop like the shadow in your image
              ),
              alignment: Alignment.center,
              child: Icon(
                categoryIcon,
                size: 30,
                color: isActive
                    ? (theme.colorScheme.primary)
                    : (theme.colorScheme.secondary),
              ),
              /* 
            Once you have your images, replace the Icon above with this:
            child: Image.asset(
              "assets/images/categories/${label.toLowerCase()}.png",
              fit: BoxFit.contain,
              width: 45,
              height: 45,
            ),
            */
            ),

            const SizedBox(height: 8),

            // 2. Category Label
            SizedBox(
              width: 75,
              height: 36,
              child: Text(
                label,
                textAlign: TextAlign.center,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: AppTextStyles.caption(context).copyWith(
                  fontWeight: isActive ? FontWeight.bold : FontWeight.normal,
                  color: isActive
                      ? theme.colorScheme.primary
                      : theme.colorScheme.secondary,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Header + Horizontal BOOK LIST SECTION
  Widget _buildBookSection({
    required BuildContext context,
    required String sectionTitle,
    required ThemeData theme,
    required List<Book> book,
    required bool isLoading,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // --- SECTION HEADER ---
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0),
          child: Row(
            crossAxisAlignment:
                CrossAxisAlignment.end, // Aligns button with bottom of text
            children: [
              // Section Title + Subtitle Column
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(sectionTitle, style: AppTextStyles.heading2(context)),
                  const SizedBox(height: 2.5),
                  // SWIPE HINT SUBTITLE
                  Text(
                    "Swipe for more →",
                    style: AppTextStyles.caption(context),
                  ),
                ],
              ),
              const Spacer(),

              // "View All" Button
              TextButton(
                onPressed: () {
                  // Navigate to the 2x2 Grid screen displaying all books of this section
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) =>
                          ViewAllBooksScreen(title: sectionTitle, books: book),
                    ),
                  );
                },
                style: TextButton.styleFrom(
                  backgroundColor: theme.colorScheme.surface,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                ),
                child: Text(
                  "View All",
                  style: AppTextStyles.bodyMuted(context),
                ),
              ),
              const SizedBox(width: 8),
            ],
          ),
        ),

        const SizedBox(height: 16),

        // --- STATIC HORIZONTAL BOOK LIST ---
        // SingleChildScrollView(
        //   scrollDirection: Axis.horizontal,
        //   padding: const EdgeInsets.symmetric(horizontal: 16.0),
        //   child: Row(
        //     crossAxisAlignment: CrossAxisAlignment.start,
        //     children: books.map((book) {
        //       return _buildBookCard(
        //         context: context,
        //         title: book["title"]!,
        //         author: book["author"]!,
        //         imagePath: book["image"]!,
        //         theme: theme,
        //       );
        //     }).toList(),
        //   ),
        // ),
        // --- DYNAMIC HORIZONTAL BOOK LIST ---
        if (isLoading)
          SizedBox(
            height: 220,
            width: double.infinity,
            child: Center(
              child: CircularProgressIndicator(
                color: theme.colorScheme.primary,
              ),
            ),
          )
        else
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 1. If loaded, but this specific category has no books
                if (book.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 30.0,
                      horizontal: 8.0,
                    ),
                    child: Text(
                      "No books available",
                      style: AppTextStyles.bodyMuted(
                        context,
                      ).copyWith(fontStyle: FontStyle.italic, fontSize: 15),
                    ),
                  )
                // 2. If there are books, map them directly inside the Row
                else
                  ...book.take(6).map((bookItem) {
                    final image = bookItem.cover_image;

                    return _buildBookCard(
                      context: context,
                      book: bookItem,
                      imagePath: image,
                      theme: theme,
                    );
                  }).toList(),
              ],
            ),
          ),
      ],
    );
  }

  // Builds the individual book card layout (Image, Title, Author)
  Widget _buildBookCard({
    required BuildContext context,
    required String imagePath,
    required Book book,
    required ThemeData theme,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: 18.0), // Spacing between the books
      child: GestureDetector(
        onTap: () {
          // Navigate to BookDetailScreen when a user clicks on the book card
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => BookDetailScreen(book: book),
            ),
          );
        },
        child: SizedBox(
          width: 140, // Keeps all book cards uniform in size
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // 1. Book Cover Image Container
              Container(
                height: 190,
                decoration: BoxDecoration(
                  color: theme.colorScheme.surface,

                  borderRadius: BorderRadius.circular(16),
                  border: AppTheme.boxBorder(context),
                  boxShadow: AppTheme.boxShadow(context),
                ),
                clipBehavior: Clip
                    .antiAlias, // Ensures the image respects the border radius
                alignment: Alignment.center,

                // Once you add your assets, swap the Icon out for your image:
                child: Image.network(
                  imagePath,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                  errorBuilder: (context, error, stackTrace) {
                    debugPrint(imagePath);
                    debugPrint(error.toString());
                    return const Icon(Icons.error, color: Colors.red);
                  },
                ),
              ),

              const SizedBox(height: 12),

              // 2. Book Title
              Text(
                book.book_title,
                maxLines: 1,
                overflow: TextOverflow
                    .ellipsis, // Adds "..." if the title is too long
                style: AppTextStyles.bodyMain(context),
              ),

              const SizedBox(height: 4),

              // 3. Author Name
              Text(
                book.author,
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
        ),
      ),
    );
  }
}
