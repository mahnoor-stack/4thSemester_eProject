<?php
// POST {uid, order_id} -> customer cancels. Only allowed while status = Pending. Stock is put back.
include "helpers.php";
$d = body();
$uid = require_uid($d);
$oid = (int) ($d['order_id'] ?? 0);

$conn->begin_transaction();
try {
    $st = $conn->prepare("SELECT status FROM orders WHERE order_id = ? AND firebase_uid = ? FOR UPDATE");
    $st->bind_param("is", $oid, $uid);
    $st->execute();
    $o = $st->get_result()->fetch_assoc();
    if (!$o)
        throw new Exception('Order not found.');
    if ($o['status'] !== 'Pending')
        throw new Exception('Only pending orders can be cancelled.');

    $re = $conn->prepare("UPDATE booksdata b JOIN order_items oi ON oi.book_id = b.book_id
        SET b.stock = b.stock + oi.quantity,
            b.status = IF(b.status = 'Out of Stock', 'Available', b.status)
        WHERE oi.order_id = ?");
    $re->bind_param("i", $oid);
    $re->execute();

    $up = $conn->prepare("UPDATE orders SET status = 'Cancelled' WHERE order_id = ?");
    $up->bind_param("i", $oid);
    $up->execute();
    $conn->commit();
    respond(['success' => true]);
} catch (Exception $e) {
    $conn->rollback();
    fail($e->getMessage());
}
