<?php

header("access-control-allow-origin: *");
header("Content-Type: application/json");

include "../connection.php";

$query = "SELECT category_id, category_name, icon_name
    FROM categories
    ORDER BY category_name";

$result = mysqli_query($conn, $query);

$arr = [];

while ($row = mysqli_fetch_assoc($result)) {
    $arr[] = $row;
}

echo json_encode($arr);

?>