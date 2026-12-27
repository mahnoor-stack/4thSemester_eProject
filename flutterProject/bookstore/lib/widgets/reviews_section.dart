// The "Ratings & Reviews" block at the bottom of Book Detail:
// average rating, "Write a review" button, list of reviews, like button.
import 'package:bookstore/providers/book_provider.dart';
import 'package:bookstore/providers/review_provider.dart';
import 'package:bookstore/theme/app_textstyle.dart';
import 'package:bookstore/theme/app_theme.dart';
import 'package:bookstore/widgets/auth_guard_sheet.dart';
import 'package:bookstore/widgets/star_row.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class ReviewsSection extends StatefulWidget {
  final int bookId;
  const ReviewsSection({super.key, required this.bookId});

  @override
  State<ReviewsSection> createState() => _ReviewsSectionState();
}

class _ReviewsSectionState extends State<ReviewsSection> {
  final TextEditingController _commentCtrl = TextEditingController();
  @override
  void initState() {
    super.initState();
    // load after the first frame so we don't rebuild while building
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context
          .read<ReviewProvider>()
          .load(widget.bookId)
          .then((_) => _syncBookRating());
    });
  }

  /// Copies the fresh average + count into BookProvider, so Home / Detail / "Top rated" see it.
  void _syncBookRating() {
    if (!mounted) return;
    final rp = context.read<ReviewProvider>();
    context.read<BookProvider>().updateBookRating(
      widget.bookId,
      rp.average,
      rp.count,
    );
  }

  void _openWriteSheet() {
    if (FirebaseAuth.instance.currentUser == null) {
      AuthGuardSheet.show(context);
      return;
    }
    final provider = context.read<ReviewProvider>();
    final mine = provider.myReview;
    int rating = mine?.rating ?? 0;
    final commentCtrl = _commentCtrl;
    bool saving = false;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheet) {
            final theme = Theme.of(context);
            return Padding(
              padding: EdgeInsets.fromLTRB(
                24,
                28,
                24,
                MediaQuery.of(context).viewInsets.bottom + 24,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    mine == null ? "Write a Review" : "Edit Your Review",
                    style: AppTextStyles.heading2(context),
                  ),
                  const SizedBox(height: 16),
                  Row(
                    children: List.generate(5, (i) {
                      return IconButton(
                        onPressed: () => setSheet(() => rating = i + 1),
                        icon: Icon(
                          i < rating
                              ? Icons.star_rounded
                              : Icons.star_outline_rounded,
                          size: 36,
                          color: Colors.amber,
                        ),
                      );
                    }),
                  ),
                  TextField(
                    controller: commentCtrl,
                    maxLines: 4,
                    decoration: InputDecoration(
                      hintText:
                          "Share what you liked (or didn't) about this book...",
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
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
                      onPressed: saving
                          ? null
                          : () async {
                              if (rating == 0) {
                                ScaffoldMessenger.of(context).showSnackBar(
                                  const SnackBar(
                                    content: Text(
                                      "Please tap a star rating first.",
                                    ),
                                  ),
                                );
                                return;
                              }
                              setSheet(() => saving = true);
                              final error = await provider.addReview(
                                widget.bookId,
                                rating,
                                commentCtrl.text.trim(),
                              );
                              if (!sheetContext.mounted) return;
                              Navigator.pop(sheetContext);
                              if (error == null) _syncBookRating();
                              if (mounted) {
                                ScaffoldMessenger.of(this.context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      error ?? "Thanks for your review!",
                                    ),
                                  ),
                                );
                              }
                            },
                      child: Text(
                        saving ? "Saving..." : "Submit Review",
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  @override
  void dispose() {
    _commentCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Consumer<ReviewProvider>(
      builder: (context, rp, _) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Ratings & Reviews",
                  style: AppTextStyles.heading2(context).copyWith(fontSize: 18),
                ),
                TextButton.icon(
                  onPressed: _openWriteSheet,
                  icon: const Icon(Icons.rate_review_outlined, size: 18),
                  label: Text(
                    rp.myReview == null ? "Write a review" : "Edit mine",
                  ),
                ),
              ],
            ),
            if (rp.count > 0)
              Row(
                children: [
                  Text(
                    rp.average.toStringAsFixed(1),
                    style: AppTextStyles.heading1(
                      context,
                    ).copyWith(fontSize: 34),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StarRow(rating: rp.average, size: 20),
                      Text(
                        "${rp.count} review${rp.count == 1 ? '' : 's'}",
                        style: AppTextStyles.bodyMuted(context),
                      ),
                    ],
                  ),
                ],
              ),
            const SizedBox(height: 12),
            if (rp.isLoading)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Center(child: CircularProgressIndicator()),
              )
            else if (rp.reviews.isEmpty)
              Text(
                "No reviews yet. Be the first to review this book!",
                style: AppTextStyles.bodyMuted(
                  context,
                ).copyWith(fontStyle: FontStyle.italic),
              )
            else
              ...rp.reviews.map(
                (r) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 12),
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: AppTheme.boxBorder(context),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 16,
                            backgroundColor: theme.colorScheme.primary
                                .withOpacity(0.15),
                            child: Text(
                              r.userName.isNotEmpty
                                  ? r.userName[0].toUpperCase()
                                  : '?',
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  r.isMine ? "${r.userName} (You)" : r.userName,
                                  style: AppTextStyles.bodyMain(
                                    context,
                                  ).copyWith(fontSize: 14),
                                ),
                                Text(
                                  r.dateOnly,
                                  style: AppTextStyles.caption(context),
                                ),
                              ],
                            ),
                          ),
                          StarRow(rating: r.rating.toDouble(), size: 16),
                        ],
                      ),
                      if (r.comment.isNotEmpty) ...[
                        const SizedBox(height: 10),
                        Text(
                          r.comment,
                          style: AppTextStyles.bodyMuted(
                            context,
                          ).copyWith(height: 1.4),
                        ),
                      ],
                      const SizedBox(height: 6),
                      InkWell(
                        onTap: () {
                          if (FirebaseAuth.instance.currentUser == null) {
                            AuthGuardSheet.show(context);
                          } else {
                            rp.toggleLike(r);
                          }
                        },
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                r.likedByMe
                                    ? Icons.thumb_up_alt_rounded
                                    : Icons.thumb_up_alt_outlined,
                                size: 18,
                                color: r.likedByMe
                                    ? theme.colorScheme.primary
                                    : theme.colorScheme.secondary,
                              ),
                              const SizedBox(width: 6),
                              Text(
                                "${r.likeCount}",
                                style: AppTextStyles.caption(context),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}
