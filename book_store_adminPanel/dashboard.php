<?php
session_start();
if (!isset($_SESSION['email'])) {
  header("Location: login.php");
  exit();
}

include "connection.php";
mysqli_set_charset($conn, "utf8mb4");
function e($v)
{
  return htmlspecialchars((string) $v, ENT_QUOTES, 'UTF-8');
}   // safe printing

include "actions.php";

$pages = [
  'dashboard' => ['file' => 'dashboard_home.php', 'icon' => 'fa-chart-line', 'label' => 'Dashboard'],
  'books' => ['file' => 'books.php', 'icon' => 'fa-book', 'label' => 'Books'],
  'categories' => ['file' => 'categories.php', 'icon' => 'fa-layer-group', 'label' => 'Categories'],
  'orders' => ['file' => 'orders.php', 'icon' => 'fa-cart-shopping', 'label' => 'Orders'],
  'reviews' => ['file' => 'reviews.php', 'icon' => 'fa-star-half-stroke', 'label' => 'Reviews & Ratings'],
  'wishlist' => ['file' => 'wishlist.php', 'icon' => 'fa-heart-circle-check', 'label' => 'Wishlist Analytics'],
];
$section = $_GET['section'] ?? 'dashboard';
if (!isset($pages[$section]))
  $section = 'dashboard';

// numbers for the right-hand "Store Overview" panel
$revenue = mysqli_fetch_assoc(mysqli_query($conn, "SELECT COALESCE(SUM(total_amount),0) AS v FROM orders WHERE status <> 'Cancelled'"))['v'];
$reviewsN = mysqli_fetch_assoc(mysqli_query($conn, "SELECT COUNT(*) AS v FROM reviews"))['v'];
$wishN = mysqli_fetch_assoc(mysqli_query($conn, "SELECT COUNT(*) AS v FROM wishlist"))['v'];
?>
<!DOCTYPE html>
<html lang="en">

<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Book Store Admin</title>
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.7.2/css/all.min.css">
  <link rel="stylesheet" href="dashboard.css">
  <link rel="stylesheet" href="books.css">
  <link rel="stylesheet" href="book-modal.css">
  <link rel="stylesheet" href="admin-pages.css">
</head>

<body>
  <div class="container">

    <!-- SIDEBAR -->
    <aside>
      <div class="top">
        <div class="logo">
          <a href="dashboard.php" style="display:flex;align-items:center;gap:10px;">
            <img src="images/logo3.png" alt="Logo" style="width:35px;height:35px;object-fit:contain;">
            <h2>Book <span class="primary">Store</span></h2>
          </a>
        </div>
        <div class="close" id="close_bar"><i class="fa-solid fa-xmark fa-2x"></i></div>
      </div>
      <div class="sidebar">
        <?php foreach ($pages as $key => $p) { ?>
          <a href="dashboard.php?section=<?= $key ?>" class="<?= $section === $key ? 'active' : '' ?>">
            <i class="fa-solid <?= $p['icon'] ?>"></i>
            <h3><?= $p['label'] ?></h3>
          </a>
        <?php } ?>
        <a href="logout.php"><i class="fa-solid fa-right-from-bracket"></i>
          <h3>Logout</h3>
        </a>
      </div>
    </aside>

    <!-- MAIN: one page is included here -->
    <main>
      <?php if (!empty($_SESSION['flash'])) { ?>
        <div class="flash flash-<?= e($_SESSION['flash']['type']) ?>"><?= e($_SESSION['flash']['msg']) ?></div>
        <?php unset($_SESSION['flash']); ?>
      <?php } ?>
      <?php include "pages/" . $pages[$section]['file']; ?>
    </main>

    <!-- RIGHT PANEL -->
    <div class="right">
      <div class="top">
        <button id="menu_bar"><i class="fa-solid fa-bars"></i></button>
        <div class="theme-toggler">
          <i class="fa-solid fa-sun active"></i><i class="fa-solid fa-moon"></i>
        </div>
        <div class="profile">
          <div class="info">
            <p><b><?= e($_SESSION['name']) ?></b></p>
            <p>Admin</p>
          </div>
        </div>
      </div>
      <div class="store_overview">
        <h2>Store Overview</h2>
        <div class="overview">
          <div class="icon"><i class="fa-solid fa-money-bill-wave"></i></div>
          <div class="right_text">
            <div class="info">
              <h3>Total Revenue</h3><small class="text-muted">Excludes cancelled</small>
            </div>
            <h3>Rs. <?= number_format($revenue) ?></h3>
          </div>
        </div>
        <div class="overview">
          <div class="icon"><i class="fa-solid fa-star"></i></div>
          <div class="right_text">
            <div class="info">
              <h3>Total Reviews</h3><small class="text-muted">User feedback</small>
            </div>
            <h3><?= (int) $reviewsN ?></h3>
          </div>
        </div>
        <div class="overview">
          <div class="icon"><i class="fa-solid fa-heart"></i></div>
          <div class="right_text">
            <div class="info">
              <h3>Wishlist Items</h3><small class="text-muted">Saved by users</small>
            </div>
            <h3><?= (int) $wishN ?></h3>
          </div>
        </div>
      </div>
    </div>

  </div>
  <script src="dashboard.js"></script>
</body>

</html>