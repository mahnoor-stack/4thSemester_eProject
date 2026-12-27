class Review {
  final int reviewId;
  final String userName;
  final int rating; // 1 - 5
  final String comment;
  final String createdAt;
  int likeCount;
  bool likedByMe;
  final bool isMine;

  Review({
    required this.reviewId,
    required this.userName,
    required this.rating,
    required this.comment,
    required this.createdAt,
    required this.likeCount,
    required this.likedByMe,
    required this.isMine,
  });

  String get dateOnly =>
      createdAt.contains(' ') ? createdAt.split(' ')[0] : createdAt;

  factory Review.fromJson(Map<String, dynamic> j) => Review(
    reviewId: int.tryParse(j['review_id'].toString()) ?? 0,
    userName: j['user_name']?.toString() ?? 'Reader',
    rating: int.tryParse(j['rating'].toString()) ?? 0,
    comment: j['comment']?.toString() ?? '',
    createdAt: j['created_at']?.toString() ?? '',
    likeCount: int.tryParse(j['like_count'].toString()) ?? 0,
    likedByMe: j['liked_by_me'].toString() == '1',
    isMine: j['is_mine'].toString() == '1',
  );
}
