<?php
// PAGE: Reviews & Ratings - average rating per book + every review (admin can remove abusive ones).
$summary = mysqli_query($conn, "SELECT b.book_title, ROUND(AVG(r.rating),1) AS avg_r, COUNT(*) AS n
    FROM reviews r JOIN booksdata b ON b.book_id = r.book_id GROUP BY b.book_id ORDER BY avg_r DESC, n DESC");
$list = mysqli_query($conn, "SELECT r.*, b.book_title,
    (SELECT COUNT(*) FROM review_likes l WHERE l.review_id = r.review_id) AS likes
    FROM reviews r JOIN booksdata b ON b.book_id = r.book_id ORDER BY r.created_at DESC");
function stars($n)
{
    return str_repeat('★', (int) round($n)) . str_repeat('☆', 5 - (int) round($n));
}
?>
<h1>Reviews &amp; Ratings</h1>

<div class="dashboard_card_block">
    <h2>Average Rating per Book</h2>
    <table class="data-table">
        <thead>
            <tr>
                <th>Book</th>
                <th>Average</th>
                <th>Reviews</th>
            </tr>
        </thead>
        <tbody>
            <?php if ($summary->num_rows === 0) { ?>
                <tr>
                    <td colspan="3">No reviews yet.</td>
                </tr><?php } ?>
            <?php while ($s = $summary->fetch_assoc()) { ?>
                <tr>
                    <td><?= e($s['book_title']) ?></td>
                    <td><span class="stars"><?= stars($s['avg_r']) ?></span> <?= $s['avg_r'] ?></td>
                    <td><?= $s['n'] ?></td>
                </tr>
            <?php } ?>
        </tbody>
    </table>
</div>

<div class="dashboard_card_block" style="margin-top:2rem;">
    <h2>All Reviews</h2>
    <table class="data-table">
        <thead>
            <tr>
                <th>Book</th>
                <th>User</th>
                <th>Rating</th>
                <th>Comment</th>
                <th>Likes</th>
                <!-- <th>Date</th> -->
                <th></th>
            </tr>
        </thead>
        <tbody>
            <?php while ($r = $list->fetch_assoc()) { ?>
                <tr>
                    <td><?= e($r['book_title']) ?></td>
                    <td><?= e($r['user_name']) ?></td>
                    <td><span class="stars"><?= stars($r['rating']) ?></span></td>
                    <td style="max-width:260px;"><?= e($r['comment']) ?></td>
                    <td><?= (int) $r['likes'] ?></td>
                    <!-- <td><?= date('d M Y', strtotime($r['created_at'])) ?></td> -->
                    <td>
                        <form method="POST" onsubmit="return confirm('Remove this review?');">
                            <input type="hidden" name="action" value="delete_review">
                            <input type="hidden" name="review_id" value="<?= $r['review_id'] ?>">
                            <button class="mini-btn mini-danger"><i class="fa-solid fa-trash"></i></button>
                        </form>
                    </td>
                </tr>
            <?php } ?>
        </tbody>
    </table>
</div>