<?php
// POST {uid, book_id} -> heart on/off. Returns {wishlisted: true|false}
include "helpers.php";
$d = body();
$uid = require_uid($d);
$bid = (int) ($d['book_id'] ?? 0);
if ($bid <= 0)
    fail('Invalid book.');

$st = $conn->prepare("SELECT wishlist_id FROM wishlist WHERE firebase_uid = ? AND book_id = ?");
$st->bind_param("si", $uid, $bid);
$st->execute();
if ($st->get_result()->num_rows > 0) {
    $x = $conn->prepare("DELETE FROM wishlist WHERE firebase_uid = ? AND book_id = ?");
    $x->bind_param("si", $uid, $bid);
    $x->execute();
    respond(['success' => true, 'wishlisted' => false]);
}
$x = $conn->prepare("INSERT INTO wishlist (firebase_uid, book_id) VALUES (?, ?)");
$x->bind_param("si", $uid, $bid);
$x->execute();
respond(['success' => true, 'wishlisted' => true]);
