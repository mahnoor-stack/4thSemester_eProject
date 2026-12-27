// The bottom sheet opened by the filter button on Home:
// Sort by (price / popularity / newest / rating), Genre chips, Author dropdown.
import 'package:bookstore/providers/book_provider.dart';
import 'package:bookstore/theme/app_textstyle.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class SortFilterSheet {
  static void show(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (_) => const _SheetBody(),
    );
  }
}

class _SheetBody extends StatelessWidget {
  const _SheetBody();

  static const _sortLabels = {
    SortOption.relevance: 'Default',
    SortOption.newest: 'Newest first',
    SortOption.priceLow: 'Price: Low to High',
    SortOption.priceHigh: 'Price: High to Low',
    SortOption.popular: 'Most popular',
    SortOption.topRated: 'Top rated',
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer<BookProvider>(
      builder: (context, p, _) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      "Sort & Filter",
                      style: AppTextStyles.heading2(context),
                    ),
                    TextButton(
                      onPressed: p.clearFilters,
                      child: const Text("Reset"),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text("Sort by", style: AppTextStyles.bodyMain(context)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: _sortLabels.entries.map((e) {
                    return ChoiceChip(
                      label: Text(e.value),
                      selected: p.sort == e.key,
                      selectedColor: theme.colorScheme.primary.withOpacity(0.2),
                      onSelected: (_) => p.setSort(e.key),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 20),
                Text("Genre", style: AppTextStyles.bodyMain(context)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 4,
                  children: [
                    ChoiceChip(
                      label: const Text("All"),
                      selected: p.selectedGenre == null,
                      onSelected: (_) => p.setGenre(null),
                    ),
                    ...p.genres.map(
                      (g) => ChoiceChip(
                        label: Text(g),
                        selected: p.selectedGenre == g,
                        selectedColor: theme.colorScheme.primary.withOpacity(
                          0.2,
                        ),
                        onSelected: (_) =>
                            p.setGenre(p.selectedGenre == g ? null : g),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Text("Author", style: AppTextStyles.bodyMain(context)),
                const SizedBox(height: 8),
                DropdownButtonFormField<String?>(
                  value: p.selectedAuthor,
                  isExpanded: true,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                  ),
                  items: [
                    const DropdownMenuItem<String?>(
                      value: null,
                      child: Text("All authors"),
                    ),
                    ...p.authors.map(
                      (a) => DropdownMenuItem<String?>(
                        value: a,
                        child: Text(a, overflow: TextOverflow.ellipsis),
                      ),
                    ),
                  ],
                  onChanged: p.setAuthor,
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: theme.colorScheme.primary,
                      foregroundColor: theme.colorScheme.onPrimary,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text(
                      "Show Results",
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
