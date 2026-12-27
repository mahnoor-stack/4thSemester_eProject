<?php
// GET ?uid=...  -> all orders of one customer (newest first) with their items.
include "helpers.php";
$uid = require_uid($_GET);

$st = $conn->prepare("SELECT order_id, status, total_amount, payment_status,
    phone, shipping_address, created_at, updated_at
    FROM orders WHERE firebase_uid = ? ORDER BY order_id DESC");
$st->bind_param("s", $uid);
$orders = all_rows($st);

$it = $conn->prepare("SELECT book_id, book_title, price, quantity, cover_image FROM order_items WHERE order_id = ?");
foreach ($orders as &$o) {
    $oid = (int) $o['order_id'];
    $it->bind_param("i", $oid);
    $o['items'] = all_rows($it);
}
respond(['success' => true, 'orders' => $orders]);
