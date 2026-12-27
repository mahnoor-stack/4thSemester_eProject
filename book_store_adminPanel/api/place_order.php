<?php
// POST -> turns the cart into a real order (Cash on Delivery only).
// {uid, name, phone, address, items:[{book_id, quantity}]}
// SAFETY: prices and stock come from MySQL, never from the phone.
// A TRANSACTION means "all steps succeed or none do".
include "helpers.php";
$d = body();
$uid = require_uid($d);
$name = trim($d['name'] ?? '');
$phone = trim($d['phone'] ?? '');
$address = trim($d['address'] ?? '');
$items = $d['items'] ?? [];

if ($name === '' || $phone === '' || $address === '')
    fail('Name, phone and address are required.');
if (!is_array($items) || count($items) === 0)
    fail('Your cart is empty.');

$conn->begin_transaction();
try {
    $lines = [];
    $total = 0.0;
    $sel = $conn->prepare("SELECT book_id, book_title, price, stock, cover_image, status
                           FROM booksdata WHERE book_id = ? FOR UPDATE");
    foreach ($items as $it) {
        $bid = (int) ($it['book_id'] ?? 0);
        $qty = (int) ($it['quantity'] ?? 0);
        if ($bid <= 0 || $qty <= 0)
            throw new Exception('Invalid item in your cart.');
        $sel->bind_param("i", $bid);
        $sel->execute();
        $b = $sel->get_result()->fetch_assoc();
        if (!$b || $b['status'] === 'Hidden')
            throw new Exception('A book in your cart is no longer available.');
        if ((int) $b['stock'] < $qty) {
            throw new Exception('Only ' . $b['stock'] . ' copy(ies) of "' . $b['book_title'] . '" left in stock.');
        }
        $total += (float) $b['price'] * $qty;
        $lines[] = [
            'id' => $bid,
            'title' => $b['book_title'],
            'price' => (float) $b['price'],
            'qty' => $qty,
            'cover' => $b['cover_image']
        ];
    }

    // status ('Pending') and payment_status ('Unpaid') use their table defaults
    $ins = $conn->prepare("INSERT INTO orders (firebase_uid, customer_name, phone, shipping_address, total_amount)
                           VALUES (?,?,?,?,?)");
    $ins->bind_param("ssssd", $uid, $name, $phone, $address, $total);
    $ins->execute();
    $orderId = $conn->insert_id;

    $insItem = $conn->prepare("INSERT INTO order_items (order_id, book_id, book_title, price, quantity, cover_image)
                               VALUES (?,?,?,?,?,?)");
    $upd = $conn->prepare("UPDATE booksdata SET stock = stock - ?,
                           status = IF(stock <= 0 AND status <> 'Hidden', 'Out of Stock', status)
                           WHERE book_id = ?");
    foreach ($lines as $l) {
        $insItem->bind_param("iisdis", $orderId, $l['id'], $l['title'], $l['price'], $l['qty'], $l['cover']);
        $insItem->execute();
        $upd->bind_param("ii", $l['qty'], $l['id']);
        $upd->execute();
    }
    $conn->commit();
    respond(['success' => true, 'order_id' => $orderId, 'total' => $total]);
} catch (Exception $e) {
    $conn->rollback();
    fail($e->getMessage());
}
