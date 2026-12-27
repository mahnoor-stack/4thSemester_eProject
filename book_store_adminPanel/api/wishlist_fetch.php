<?php
// GET ?uid=... -> the customer's wishlist as full book rows
include "helpers.php";
$uid = require_uid($_GET);
$st = $conn->prepare(BOOK_SELECT . " INNER JOIN wishlist w ON w.book_id = b.book_id
    WHERE w.firebase_uid = ? AND b.status <> 'Hidden' ORDER BY w.created_at DESC");
$st->bind_param("s", $uid);
respond(['success' => true, 'books' => all_rows($st)]);
