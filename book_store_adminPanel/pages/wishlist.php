<?php
// PAGE: Wishlist Analytics - which books do customers save most? (helps decide what to restock/promote)
$rows = mysqli_query($conn, "SELECT b.book_title, b.author, b.stock, COUNT(w.wishlist_id) AS hearts
    FROM wishlist w JOIN booksdata b ON b.book_id = w.book_id GROUP BY b.book_id ORDER BY hearts DESC LIMIT 15");
$data = mysqli_fetch_all($rows, MYSQLI_ASSOC);
$max = $data ? max(array_column($data, 'hearts')) : 1;
$total = mysqli_fetch_assoc(mysqli_query($conn, "SELECT COUNT(*) AS v FROM wishlist"))['v'];
?>
<h1>Wishlist Analytics</h1>
<p class="section-subtitle">
    <?= (int) $total ?> books are currently saved in customers' wishlists.
</p>

<div class="dashboard_card_block">
    <h2>Most Wishlisted Books</h2>
    <table class="data-table">
        <thead>
            <tr>
                <th>Rank</th>
                <th>Book</th>
                <th>Author</th>
                <th>Popularity</th>
                <th>Stock</th>
            </tr>
        </thead>
        <tbody>
            <?php if (!$data) { ?>
                <tr>
                    <td colspan="5">Nobody has used the wishlist yet.</td>
                </tr>
            <?php } ?>
            <?php foreach ($data as $i => $r) { ?>
                <tr>
                    <td>#
                        <?= $i + 1 ?>
                    </td>
                    <td>
                        <?= e($r['book_title']) ?>
                    </td>
                    <td>
                        <?= e($r['author']) ?>
                    </td>
                    <td>
                        <div class="bar"><span style="width:<?= round($r['hearts'] / $max * 100) ?>%"></span></div>
                        <?= $r['hearts'] ?> ♥
                    </td>
                    <td class="<?= $r['stock'] <= 5 ? 'stock-danger' : '' ?>">
                        <?= $r['stock'] ?>
                    </td>
                </tr>
            <?php } ?>
        </tbody>
    </table>
</div>