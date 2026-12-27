<?php
// PAGE: Dashboard home - real numbers instead of the old fake ones.
$totalBooks = mysqli_fetch_assoc(mysqli_query($conn, "SELECT COUNT(*) AS v FROM booksdata"))['v'];
$totalUsers = mysqli_fetch_assoc(mysqli_query($conn, "SELECT COUNT(*) AS v FROM users"))['v'];
$totalOrders = mysqli_fetch_assoc(mysqli_query($conn, "SELECT COUNT(*) AS v FROM orders"))['v'];

$recent = mysqli_query($conn, "SELECT o.order_id, o.customer_name, o.total_amount, o.status,
    (SELECT GROUP_CONCAT(CONCAT(book_title,' x',quantity) SEPARATOR ', ') FROM order_items WHERE order_id = o.order_id) AS items
    FROM orders o ORDER BY o.order_id DESC LIMIT 5");
$low = mysqli_query($conn, "SELECT book_id, book_title, author, stock FROM booksdata WHERE stock <= 5 ORDER BY stock ASC LIMIT 6");
$top = mysqli_query($conn, "SELECT b.book_title, b.genre, SUM(oi.quantity) AS sold
    FROM order_items oi JOIN orders o ON o.order_id = oi.order_id AND o.status <> 'Cancelled'
    JOIN booksdata b ON b.book_id = oi.book_id GROUP BY b.book_id ORDER BY sold DESC LIMIT 5");
?>
<h1>Dashboard</h1>

<div class="insights">
    <div class="books"><i class="fa-solid fa-book-open"></i>
        <div class="middle">
            <div class="left">
                <h3>Total Books</h3>
                <h1><?= (int) $totalBooks ?> Books</h1>
            </div>
        </div>
    </div>
    <div class="users"><i class="fa-solid fa-users"></i>
        <div class="middle">
            <div class="left">
                <h3>Registered Users</h3>
                <h1><?= (int) $totalUsers ?> Users</h1>
            </div>
        </div>
    </div>
    <div class="orders"><i class="fa-solid fa-cart-shopping"></i>
        <div class="middle">
            <div class="left">
                <h3>Total Orders</h3>
                <h1><?= (int) $totalOrders ?> Orders</h1>
            </div>
        </div>
    </div>
</div>

<div class="bookstore_workspace">
    <div class="main_tables_pane">

        <div class="dashboard_card_block">
            <h2>Recent Orders</h2>
            <table>
                <thead>
                    <tr>
                        <th>Order</th>
                        <th>Customer</th>
                        <th>Items</th>
                        <th>Total</th>
                        <th>Status</th>
                    </tr>
                </thead>
                <tbody>
                    <?php if (mysqli_num_rows($recent) === 0) { ?>
                        <tr>
                            <td colspan="5">No orders yet.</td>
                        </tr><?php } ?>
                    <?php while ($r = mysqli_fetch_assoc($recent)) { ?>
                        <tr>
                            <td><a
                                    href="dashboard.php?section=orders&view_order=<?= $r['order_id'] ?>">#<?= $r['order_id'] ?></a>
                            </td>
                            <td><?= e($r['customer_name']) ?></td>
                            <td><?= e($r['items']) ?></td>
                            <td>Rs. <?= number_format($r['total_amount']) ?></td>
                            <td><span class="pill pill-<?= strtolower($r['status']) ?>"><?= e($r['status']) ?></span></td>
                        </tr>
                    <?php } ?>
                </tbody>
            </table>
        </div>

        <div class="dashboard_card_block" style="margin-top:2rem;">
            <h2>Low Stock Alert</h2>
            <table>
                <thead>
                    <tr>
                        <th>Book</th>
                        <th>Author</th>
                        <th>Stock</th>
                        <th>Action</th>
                    </tr>
                </thead>
                <tbody>
                    <?php if (mysqli_num_rows($low) === 0) { ?>
                        <tr>
                            <td colspan="4">All books are well stocked.</td>
                        </tr><?php } ?>
                    <?php while ($r = mysqli_fetch_assoc($low)) { ?>
                        <tr>
                            <td><?= e($r['book_title']) ?></td>
                            <td><?= e($r['author']) ?></td>
                            <td class="stock-danger"><?= $r['stock'] == 0 ? 'Out of stock' : $r['stock'] . ' left' ?></td>
                            <td><a class="restock-link"
                                    href="dashboard.php?section=books&edit_id=<?= $r['book_id'] ?>">Restock</a></td>
                        </tr>
                    <?php } ?>
                </tbody>
            </table>
        </div>

        <div class="dashboard_card_block" style="margin-top:2rem;">
            <h2>Top Selling Books</h2>
            <table>
                <thead>
                    <tr>
                        <th>Rank</th>
                        <th>Book</th>
                        <th>Genre</th>
                        <th>Copies Sold</th>
                    </tr>
                </thead>
                <tbody>
                    <?php $i = 1;
                    if (mysqli_num_rows($top) === 0) { ?>
                        <tr>
                            <td colspan="4">No sales yet.</td>
                        </tr><?php } ?>
                    <?php while ($r = mysqli_fetch_assoc($top)) { ?>
                        <tr>
                            <td>#<?= $i++ ?></td>
                            <td><?= e($r['book_title']) ?></td>
                            <td><?= e($r['genre']) ?></td>                            
                            <td><?= (int) $r['sold'] === 1 ? '1 copy' : (int) $r['sold'] . ' copies' ?>
                            </td>

                        </tr>
                    <?php } ?>
                </tbody>
            </table>
        </div>

    </div>
</div>