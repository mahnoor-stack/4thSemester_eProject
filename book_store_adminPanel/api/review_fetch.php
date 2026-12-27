<?php
// GET ?book_id=..&uid=.. (uid optional) -> reviews of a book + average + like info
include "helpers.php";
$bid = (int) ($_GET['book_id'] ?? 0);
$uid = trim($_GET['uid'] ?? '');

$st = $conn->prepare("SELECT r.review_id, r.user_name, r.rating, r.comment, r.created_at,
    (SELECT COUNT(*) FROM review_likes l WHERE l.review_id = r.review_id) AS like_count,
    EXISTS(SELECT 1 FROM review_likes l WHERE l.review_id = r.review_id AND l.firebase_uid = ?) AS liked_by_me,
    (r.firebase_uid = ?) AS is_mine
    FROM reviews r WHERE r.book_id = ? ORDER BY r.created_at DESC");
$st->bind_param("ssi", $uid, $uid, $bid);
$reviews = all_rows($st);

$sum = 0;
foreach ($reviews as $r)
    $sum += (int) $r['rating'];
$count = count($reviews);
respond([
    'success' => true,
    'reviews' => $reviews,
    'count' => $count,
    'average' => $count ? round($sum / $count, 1) : 0
]);
