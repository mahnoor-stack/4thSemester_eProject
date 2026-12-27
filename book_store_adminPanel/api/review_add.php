<?php
// POST {uid, book_id, user_name, rating 1-5, comment} -> add OR update the customer's review
include "helpers.php";
$d = body();
$uid = require_uid($d);
$bid = (int) ($d['book_id'] ?? 0);
$rating = (int) ($d['rating'] ?? 0);
$comment = trim($d['comment'] ?? '');
$name = trim($d['user_name'] ?? '') ?: 'Reader';
if ($bid <= 0)
    fail('Invalid book.');
if ($rating < 1 || $rating > 5)
    fail('Rating must be between 1 and 5.');

$st = $conn->prepare("INSERT INTO reviews (book_id, firebase_uid, user_name, rating, comment) VALUES (?,?,?,?,?)
    ON DUPLICATE KEY UPDATE rating = VALUES(rating), comment = VALUES(comment), user_name = VALUES(user_name)");
$st->bind_param("issis", $bid, $uid, $name, $rating, $comment);
$st->execute();
respond(['success' => true]);
