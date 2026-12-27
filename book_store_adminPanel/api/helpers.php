<?php
// ============================================================
// Tiny toolbox shared by every API file.
// Each API file starts with:  include "helpers.php";
// ============================================================
header("Access-Control-Allow-Origin: *");
header("Access-Control-Allow-Headers: Content-Type");
header("Content-Type: application/json; charset=utf-8");
if (($_SERVER['REQUEST_METHOD'] ?? '') === 'OPTIONS') {
    exit;
}

include __DIR__ . "/../connection.php";      // gives us $conn (the MySQL connection)
mysqli_set_charset($conn, "utf8mb4");

// If anything crashes, send a JSON error instead of an ugly PHP page.
set_exception_handler(function ($e) {
    http_response_code(500);
    echo json_encode(['success' => false, 'message' => 'Server error: ' . $e->getMessage()]);
});

function respond($data, $code = 200)
{            // send JSON and stop
    http_response_code($code);
    echo json_encode($data);
    exit;
}
function fail($message, $code = 400)
{            // send an error and stop
    respond(['success' => false, 'message' => $message], $code);
}
function body()
{                                 // read JSON sent by Flutter (or normal form data)
    $d = json_decode(file_get_contents('php://input'), true);
    return is_array($d) ? $d : $_POST;
}
function require_uid($d)
{                        // every personal API needs the Firebase UID
    $uid = trim((string) ($d['uid'] ?? ''));
    if ($uid === '')
        fail('Missing user id', 401);
    return $uid;
}
function all_rows($stmt)
{                        // run a prepared statement -> array of rows
    $stmt->execute();
    return $stmt->get_result()->fetch_all(MYSQLI_ASSOC);
}

// One SELECT that gives a book + category name + popularity + rating.
// Used by book_fetch.php and wishlist_fetch.php so they return the same shape.
const BOOK_SELECT = "SELECT b.*,
        COALESCE(c.category_name, b.category) AS category_name,
        c.icon_name,
        COALESCE((SELECT SUM(oi.quantity) FROM order_items oi
                  JOIN orders o ON o.order_id = oi.order_id
                  WHERE oi.book_id = b.book_id AND o.status <> 'Cancelled'), 0) AS sold_count,
        COALESCE((SELECT ROUND(AVG(r.rating),1) FROM reviews r WHERE r.book_id = b.book_id), 0) AS avg_rating,
        (SELECT COUNT(*) FROM reviews r WHERE r.book_id = b.book_id) AS review_count
    FROM booksdata b
    LEFT JOIN categories c ON b.category_id = c.category_id ";
