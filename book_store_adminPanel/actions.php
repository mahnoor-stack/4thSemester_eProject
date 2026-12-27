<?php
// ============================================================
// actions.php - every button that CHANGES data lands here (all are POST forms).
// After the change we redirect back (so refreshing never re-submits the form)
// and leave a one-time message in $_SESSION['flash'].
// ============================================================
function flash($msg, $type = 'success')
{
    $_SESSION['flash'] = ['msg' => $msg, 'type' => $type];
}
function go($url)
{
    header("Location: $url");
    exit();
}

// Saves an uploaded cover and returns its path (or $old if nothing was uploaded).
function save_cover($old)
{
    if (!isset($_FILES['cover_image']) || $_FILES['cover_image']['error'] !== 0)
        return $old;
    $ext = strtolower(pathinfo($_FILES['cover_image']['name'], PATHINFO_EXTENSION));
    if (!in_array($ext, ['jpg', 'jpeg', 'png', 'webp'])) {
        flash('Only JPG, PNG or WEBP images are allowed.', 'error');
        return $old;
    }
    if (@getimagesize($_FILES['cover_image']['tmp_name']) === false) {
        flash('That file is not a real image.', 'error');
        return $old;
    }
    $dir = "uploads/books/";
    if (!is_dir($dir))
        mkdir($dir, 0777, true);
    $path = $dir . "book_" . time() . "_" . uniqid() . "." . $ext;
    return move_uploaded_file($_FILES['cover_image']['tmp_name'], $path) ? $path : $old;
}

// Puts the stock of an order's books back (used when an order is cancelled).
function restock_order($conn, $orderId)
{
    $re = $conn->prepare("UPDATE booksdata b JOIN order_items oi ON oi.book_id = b.book_id
        SET b.stock = b.stock + oi.quantity, b.status = IF(b.status = 'Out of Stock', 'Available', b.status)
        WHERE oi.order_id = ?");
    $re->bind_param("i", $orderId);
    $re->execute();
}

if ($_SERVER['REQUEST_METHOD'] !== 'POST' || !isset($_POST['action']))
    return;
$action = $_POST['action'];

// ---------- BOOKS ----------
if ($action === 'add_book' || $action === 'update_book') {
    $title = trim($_POST['book_title']);
    $author = trim($_POST['author']);
    $genre = trim($_POST['genre']);
    $catId = (int) $_POST['category_id'];
    $desc = trim($_POST['description']);
    $price = (float) $_POST['price'];
    $stock = max(0, (int) $_POST['stock']);
    $pages = (int) $_POST['pages'];
    $tag = $_POST['display_tag'];
    $wantHidden = ($_POST['status'] ?? '') === 'Hidden';
    $status = $wantHidden ? 'Hidden' : ($stock === 0 ? 'Out of Stock' : 'Available');

    // The category NAME is copied into the old "category" text column to keep it consistent.
    $cs = $conn->prepare("SELECT category_name FROM categories WHERE category_id = ?");
    $cs->bind_param("i", $catId);
    $cs->execute();
    $c = $cs->get_result()->fetch_assoc();
    if (!$c) {
        flash('Please choose a valid category.', 'error');
        go("dashboard.php?section=books");
    }
    $catName = $c['category_name'];

    if ($action === 'add_book') {
        $img = save_cover("uploads/books/default.png");
        $st = $conn->prepare("INSERT INTO booksdata (book_title, author, genre, category, category_id, description,
            price, stock, cover_image, pages, display_tag, status) VALUES (?,?,?,?,?,?,?,?,?,?,?,?)");
        $st->bind_param("ssssisdisiss", $title, $author, $genre, $catName, $catId, $desc, $price, $stock, $img, $pages, $tag, $status);
        $st->execute();
        flash('New book added successfully!');
    } else {
        $id = (int) $_POST['book_id'];
        $old = $conn->prepare("SELECT cover_image FROM booksdata WHERE book_id = ?");
        $old->bind_param("i", $id);
        $old->execute();
        $o = $old->get_result()->fetch_assoc();
        $img = save_cover($o['cover_image'] ?? "uploads/books/default.png");
        $st = $conn->prepare("UPDATE booksdata SET book_title=?, author=?, genre=?, category=?, category_id=?,
            description=?, price=?, stock=?, cover_image=?, pages=?, display_tag=?, status=? WHERE book_id=?");
        $st->bind_param("ssssisdisissi", $title, $author, $genre, $catName, $catId, $desc, $price, $stock, $img, $pages, $tag, $status, $id);
        $st->execute();
        flash('Book updated successfully!');
    }
    go("dashboard.php?section=books");
}

if ($action === 'delete_book') {
    $id = (int) $_POST['book_id'];
    $st = $conn->prepare("DELETE FROM booksdata WHERE book_id = ?");
    $st->bind_param("i", $id);
    $st->execute();
    flash('Book deleted.');
    go("dashboard.php?section=books");
}

// ---------- CATEGORIES ----------
if ($action === 'add_category' || $action === 'update_category') {
    $name = trim($_POST['category_name']);
    $icon = trim($_POST['icon_name']);
    if ($name === '') {
        flash('Category name is required.', 'error');
        go("dashboard.php?section=categories");
    }
    try {
        if ($action === 'add_category') {
            $st = $conn->prepare("INSERT INTO categories (category_name, icon_name) VALUES (?,?)");
            $st->bind_param("ss", $name, $icon);
            $st->execute();
            flash('Category added.');
        } else {
            $id = (int) $_POST['category_id'];
            $st = $conn->prepare("UPDATE categories SET category_name=?, icon_name=? WHERE category_id=?");
            $st->bind_param("ssi", $name, $icon, $id);
            $st->execute();
            // keep the copied text column in the books table in sync
            $sy = $conn->prepare("UPDATE booksdata SET category = ? WHERE category_id = ?");
            $sy->bind_param("si", $name, $id);
            $sy->execute();
            flash('Category updated.');
        }
    } catch (mysqli_sql_exception $e) {
        flash('That category name already exists.', 'error');
    }
    go("dashboard.php?section=categories");
}

if ($action === 'delete_category') {
    $id = (int) $_POST['category_id'];
    $chk = $conn->prepare("SELECT COUNT(*) AS n FROM booksdata WHERE category_id = ?");
    $chk->bind_param("i", $id);
    $chk->execute();
    if ((int) $chk->get_result()->fetch_assoc()['n'] > 0) {
        flash('This category still has books. Move or delete those books first.', 'error');
    } else {
        $st = $conn->prepare("DELETE FROM categories WHERE category_id = ?");
        $st->bind_param("i", $id);
        $st->execute();
        flash('Category deleted.');
    }
    go("dashboard.php?section=categories");
}

// ---------- ORDERS ----------
if ($action === 'update_order') {
    $id = (int) $_POST['order_id'];
    $new = $_POST['status'];
    if (!in_array($new, ['Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled']))
        go("dashboard.php?section=orders");

    $conn->begin_transaction();
    $cur = $conn->prepare("SELECT status, payment_status FROM orders WHERE order_id = ? FOR UPDATE");
    $cur->bind_param("i", $id);
    $cur->execute();
    $o = $cur->get_result()->fetch_assoc();
    if ($o && $o['status'] !== $new) {
        if ($o['status'] === 'Cancelled') {
            flash('A cancelled order cannot be re-opened.', 'error');
            $conn->rollback();
            go("dashboard.php?section=orders");
        }
        $pay = $o['payment_status'];
        if ($new === 'Cancelled')
            restock_order($conn, $id);   // books go back to stock
        if ($new === 'Delivered')
            $pay = 'Paid';               // cash was collected by the courier
        $up = $conn->prepare("UPDATE orders SET status = ?, payment_status = ? WHERE order_id = ?");
        $up->bind_param("ssi", $new, $pay, $id);
        $up->execute();
        flash("Order #$id is now $new.");
    }
    $conn->commit();
    go("dashboard.php?section=orders&view_order=$id");
}

// ---------- REVIEWS ----------
if ($action === 'delete_review') {
    $id = (int) $_POST['review_id'];
    $st = $conn->prepare("DELETE FROM reviews WHERE review_id = ?");
    $st->bind_param("i", $id);
    $st->execute();
    flash('Review removed.');
    go("dashboard.php?section=reviews");
}
