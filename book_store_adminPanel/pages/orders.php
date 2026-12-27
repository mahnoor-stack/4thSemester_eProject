<?php
// PAGE: Orders - list, filter by status, open one order and change its status.
// Changing the status here is what customers see as "tracking" in the app.
$statuses = ['Pending', 'Processing', 'Shipped', 'Delivered', 'Cancelled'];
$filter = $_GET['status'] ?? '';
if (!in_array($filter, $statuses))
    $filter = '';

$sql = "SELECT o.*, (SELECT COUNT(*) FROM order_items WHERE order_id = o.order_id) AS n_items FROM orders o";
if ($filter !== '') {
    $st = $conn->prepare($sql . " WHERE o.status = ? ORDER BY o.order_id DESC");
    $st->bind_param("s", $filter);
    $st->execute();
    $orders = $st->get_result();
} else {
    $orders = mysqli_query($conn, $sql . " ORDER BY o.order_id DESC");
}

$view = null;
$viewItems = [];
if (isset($_GET['view_order'])) {
    $id = (int) $_GET['view_order'];
    $st = $conn->prepare("SELECT * FROM orders WHERE order_id = ?");
    $st->bind_param("i", $id);
    $st->execute();
    $view = $st->get_result()->fetch_assoc();
    if ($view) {
        $it = $conn->prepare("SELECT * FROM order_items WHERE order_id = ?");
        $it->bind_param("i", $id);
        $it->execute();
        $viewItems = $it->get_result()->fetch_all(MYSQLI_ASSOC);
    }
}
?>
<h1>Orders</h1>
<div class="tabs">
    <a href="dashboard.php?section=orders" class="<?= $filter === '' ? 'on' : '' ?>">All</a>
    <?php foreach ($statuses as $s) { ?>
        <a href="dashboard.php?section=orders&status=<?= $s ?>" class="<?= $filter === $s ? 'on' : '' ?>"><?= $s ?></a>
    <?php } ?>
</div>

<div class="dashboard_card_block">
    <table class="data-table">
        <thead>
            <tr>
                <th>Order</th>
                <th>Customer</th>
                <th>Items</th>
                <th>Total</th>
                <th>Payment</th>
                <th>Status</th>
                <th>Date</th>
                <th></th>
            </tr>
        </thead>
        <tbody>
            <?php if ($orders->num_rows === 0) { ?>
                <tr>
                    <td colspan="8">No orders found.</td>
                </tr><?php } ?>
            <?php while ($o = $orders->fetch_assoc()) { ?>
                <tr>
                    <td>#<?= $o['order_id'] ?></td>
                    <td><?= e($o['customer_name']) ?><br><small class="text-muted"><?= e($o['phone']) ?></small></td>
                    <td><?= (int) $o['n_items'] ?></td>
                    <td>Rs. <?= number_format($o['total_amount']) ?></td>
                    <td>Cash on Delivery<br><small class="text-muted"><?= e($o['payment_status']) ?></small></td>
                    <td><span class="pill pill-<?= strtolower($o['status']) ?>"><?= e($o['status']) ?></span></td>
                    <td><?= date('d M Y', strtotime($o['created_at'])) ?></td>
                    <td><a class="mini-btn" href="dashboard.php?section=orders&view_order=<?= $o['order_id'] ?>">View</a>
                    </td>
                </tr>
            <?php } ?>
        </tbody>
    </table>
</div>

<?php if ($view) { ?>
    <div class="modal-overlay" style="display:flex;"
        data-redirect="dashboard.php?section=orders<?= $filter ? '&status=' . $filter : '' ?>">
        <div class="modal-content">
            <div class="modal-header">
                <h2>Order #<?= $view['order_id'] ?></h2><button class="close-modal-x" data-close>&times;</button>
            </div>
            <div class="modal-form">
                <p><b>Customer:</b> <?= e($view['customer_name']) ?> · <?= e($view['phone']) ?></p>
                <p><b>Ship to:</b> <?= e($view['shipping_address']) ?></p>
                <p><b>Payment:</b> Cash on Delivery (<?= e($view['payment_status']) ?>)</p>
                <table class="data-table" style="margin:12px 0;">
                    <thead>
                        <tr>
                            <th>Book</th>
                            <th>Qty</th>
                            <th>Price</th>
                        </tr>
                    </thead>
                    <tbody>
                        <?php foreach ($viewItems as $i) { ?>
                            <tr>
                                <td><?= e($i['book_title']) ?></td>
                                <td><?= $i['quantity'] ?></td>
                                <td>Rs. <?= number_format($i['price'] * $i['quantity']) ?></td>
                            </tr>
                        <?php } ?>
                        <tr>
                            <td colspan="2"><b>Total</b></td>
                            <td><b>Rs. <?= number_format($view['total_amount']) ?></b></td>
                        </tr>
                    </tbody>
                </table>
                <?php if ($view['status'] === 'Cancelled') { ?>
                    <p class="text-muted">This order was cancelled and can't be changed.</p>
                <?php } else { ?>
                    <form method="POST" class="status-form">
                        <input type="hidden" name="action" value="update_order">
                        <input type="hidden" name="order_id" value="<?= $view['order_id'] ?>">
                        <label><b>Update status</b></label>
                        <select name="status">
                            <?php foreach ($statuses as $s)
                                echo "<option " . ($view['status'] === $s ? 'selected' : '') . ">$s</option>"; ?>
                        </select>
                        <button class="btn-primary-submit" type="submit">Save</button>
                    </form>
                <?php } ?>
            </div>
        </div>
    </div>
<?php } ?>