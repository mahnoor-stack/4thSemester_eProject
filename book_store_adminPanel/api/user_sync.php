<?php
include "helpers.php";
$d = body();
$uid = require_uid($d);
$name = trim($d['name'] ?? '');
$email = trim($d['email'] ?? '');
$address = isset($d['address']) ? trim($d['address']) : null;

if ($name !== '') {
    $st = $conn->prepare("INSERT INTO users (firebase_uid, name, email, address) VALUES (?,?,?,?)
        ON DUPLICATE KEY UPDATE name = VALUES(name), email = VALUES(email),
        address = COALESCE(VALUES(address), address)");
    $st->bind_param("ssss", $uid, $name, $email, $address);
} else {
    $fallback = 'Reader';
    $st = $conn->prepare("INSERT INTO users (firebase_uid, name, email, address) VALUES (?,?,?,?)
        ON DUPLICATE KEY UPDATE email = VALUES(email), address = COALESCE(VALUES(address), address)");
    $st->bind_param("ssss", $uid, $fallback, $email, $address);
}
$st->execute();
respond(['success' => true]);
