<?php
// POST {uid, review_id} -> like / unlike a review
include "helpers.php";
$d = body();
$uid = require_uid($d);
$rid = (int) ($d['review_id'] ?? 0);
if ($rid <= 0)
    fail('Invalid review.');

$st = $conn->prepare("SELECT like_id FROM review_likes WHERE review_id = ? AND firebase_uid = ?");
$st->bind_param("is", $rid, $uid);
$st->execute();
if ($st->get_result()->num_rows > 0) {
    $x = $conn->prepare("DELETE FROM review_likes WHERE review_id = ? AND firebase_uid = ?");
    $x->bind_param("is", $rid, $uid);
    $x->execute();
    respond(['success' => true, 'liked' => false]);
}
$x = $conn->prepare("INSERT INTO review_likes (review_id, firebase_uid) VALUES (?, ?)");
$x->bind_param("is", $rid, $uid);
$x->execute();
respond(['success' => true, 'liked' => true]);
