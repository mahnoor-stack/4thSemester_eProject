<?php
include "helpers.php";
$result = mysqli_query($conn, BOOK_SELECT . "WHERE b.status <> 'Hidden' ORDER BY b.book_id DESC");
echo json_encode(mysqli_fetch_all($result, MYSQLI_ASSOC));