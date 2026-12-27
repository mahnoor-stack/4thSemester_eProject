<?php
// PAGE: Books - grid of all books + Add / Edit popups + Delete.
$cats = mysqli_fetch_all(mysqli_query($conn, "SELECT category_id, category_name FROM categories ORDER BY category_name"), MYSQLI_ASSOC);
$books = mysqli_query($conn, "SELECT b.*, COALESCE(c.category_name, b.category) AS cat_name
    FROM booksdata b LEFT JOIN categories c ON c.category_id = b.category_id ORDER BY b.book_id DESC");

$edit = null;
if (isset($_GET['edit_id'])) {
    $id = (int) $_GET['edit_id'];
    $st = $conn->prepare("SELECT * FROM booksdata WHERE book_id = ?");
    $st->bind_param("i", $id);
    $st->execute();
    $edit = $st->get_result()->fetch_assoc();
}

// Draws the <option> list of categories (selected one is marked)
function cat_options($cats, $selected = 0)
{
    foreach ($cats as $c) {
        $sel = ((int) $selected === (int) $c['category_id']) ? 'selected' : '';
        echo "<option value='{$c['category_id']}' $sel>" . e($c['category_name']) . "</option>";
    }
}
?>
<h1>Book Inventory Management</h1>
<div class="book-actions-bar">
    <button class="btn-add-book" data-open="addBookModal"><i class="fa-solid fa-plus"></i> Add New Book</button>
</div>

<div class="book-grid-container">
    <?php while ($b = mysqli_fetch_assoc($books)) {
        $tagClass = ['Bestseller' => 'tag-bestseller', 'New Arrival' => 'tag-new-arrival'][$b['display_tag']] ?? 'tag-standard';
        if ($b['stock'] == 0) {
            $sc = 'out-of-stock';
            $st = 'Out of Stock';
        } elseif ($b['stock'] <= 5) {
            $sc = 'low-stock';
            $st = $b['stock'] . ' Left Only';
        } else {
            $sc = 'normal-stock';
            $st = $b['stock'] . ' In Stock';
        }
        ?>
        <div class="book-item-card">
            <div class="card-image-wrapper">
                <img src="<?= e($b['cover_image']) ?>" alt="Cover">
                <span class="card-badge <?= $tagClass ?>"><?= e($b['display_tag']) ?></span>
            </div>
            <div class="card-details">
                <h3 class="book-title"><?= e($b['book_title']) ?></h3>
                <p class="book-author">by <?= e($b['author']) ?></p>
                <span
                    class="book-category"><?= e($b['cat_name']) ?: 'No category' ?><?= $b['status'] === 'Hidden' ? ' · Hidden' : '' ?></span>
                <div class="card-meta">
                    <span class="book-price">Rs. <?= number_format($b['price']) ?></span>
                    <span class="book-stock <?= $sc ?>"><?= $st ?></span>
                </div>
            </div>
            <div class="card-actions">
                <a href="dashboard.php?section=books&edit_id=<?= $b['book_id'] ?>" class="action-btn edit" title="Edit"><i
                        class="fa-solid fa-pen-to-square"></i></a>
                <form method="POST" style="flex:1;display:flex;"
                    onsubmit="return confirm('Delete this book permanently?');">
                    <input type="hidden" name="action" value="delete_book">
                    <input type="hidden" name="book_id" value="<?= $b['book_id'] ?>">
                    <button type="submit" class="action-btn delete" title="Delete"><i
                            class="fa-solid fa-trash"></i></button>
                </form>
            </div>
        </div>
    <?php } ?>
</div>

<!-- ADD BOOK POPUP -->
<div id="addBookModal" class="modal-overlay" style="display:none;">
    <div class="modal-content"  style="max-height: 85vh; overflow-y: auto;">
        <div class="modal-header">
            <h2>Add New Book</h2><button class="close-modal-x" data-close>&times;</button>
        </div>
        <form method="POST" enctype="multipart/form-data" class="modal-form">
            <input type="hidden" name="action" value="add_book">
            <div class="form-grid">
                <div class="form-group"><label>Book Title*</label><input type="text" name="book_title" required></div>
                <div class="form-group"><label>Author*</label><input type="text" name="author" required></div>
                <div class="form-group"><label>Genre*</label><input type="text" name="genre" required
                        placeholder="e.g. Fantasy"></div>
                <div class="form-group"><label>Category*</label>
                    <select name="category_id" required>
                        <option value="">Choose...</option><?php cat_options($cats); ?>
                    </select>
                </div>
                <div class="form-group"><label>Price (Rs.)*</label><input type="number" name="price" step="0.01" min="0"
                        required></div>
                <div class="form-group"><label>Stock*</label><input type="number" name="stock" min="0" required></div>
                <div class="form-group"><label>Pages</label><input type="number" name="pages" min="1" required></div>
                <div class="form-group"><label>Book Label</label>
                    <select name="display_tag">
                        <option>Standard</option>
                        <option>Bestseller</option>
                        <option>New Arrival</option>
                    </select>
                </div>
                <div class="form-group"><label>Visibility</label>
                    <select name="status">
                        <option value="Available">Visible in app</option>
                        <option value="Hidden">Hidden from app</option>
                    </select>
                </div>
                <div class="form-group full-width"><label>Cover Image*</label>
                    <div class="file-upload-wrapper"><input type="file" name="cover_image" accept="image/*" required>
                    </div>
                </div>
                <div class="form-group full-width"><label>Description</label><textarea name="description"
                        rows="3"></textarea></div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn-secondary" data-close>Cancel</button>
                <button type="submit" class="btn-primary-submit">Save Book</button>
            </div>
        </form>
    </div>
</div>

<!-- EDIT BOOK POPUP (opens automatically when the URL has ?edit_id=) -->
<?php if ($edit) { ?>
    <div id="updateBookModal" class="modal-overlay" style="display:flex;" data-redirect="dashboard.php?section=books">
        <div class="modal-content" style="max-height: 85vh; overflow-y: auto;">
            <div class="modal-header">
                <h2>Edit Book</h2><button class="close-modal-x" data-close>&times;</button>
            </div>
            <form method="POST" enctype="multipart/form-data" class="modal-form">
                <input type="hidden" name="action" value="update_book">
                <input type="hidden" name="book_id" value="<?= $edit['book_id'] ?>">
                <div class="form-grid">
                    <div class="form-group"><label>Book Title*</label><input type="text" name="book_title"
                            value="<?= e($edit['book_title']) ?>" required></div>
                    <div class="form-group"><label>Author*</label><input type="text" name="author"
                            value="<?= e($edit['author']) ?>" required></div>
                    <div class="form-group"><label>Genre*</label><input type="text" name="genre"
                            value="<?= e($edit['genre']) ?>" required></div>
                    <div class="form-group"><label>Category*</label>
                        <select name="category_id" required>
                            <option value="">Choose...</option><?php cat_options($cats, $edit['category_id']); ?>
                        </select>
                    </div>
                    <div class="form-group"><label>Price (Rs.)*</label><input type="number" name="price" step="0.01"
                            value="<?= e($edit['price']) ?>" required></div>
                    <div class="form-group"><label>Stock*</label><input type="number" name="stock" min="0"
                            value="<?= e($edit['stock']) ?>" required></div>
                    <div class="form-group"><label>Pages</label><input type="number" name="pages"
                            value="<?= e($edit['pages']) ?>" required></div>
                    <div class="form-group"><label>Book Label</label>
                        <select name="display_tag">
                            <?php foreach (['Standard', 'Bestseller', 'New Arrival'] as $t)
                                echo "<option " . ($edit['display_tag'] === $t ? 'selected' : '') . ">$t</option>"; ?>
                        </select>
                    </div>
                    <div class="form-group"><label>Visibility</label>
                        <select name="status">
                            <option value="Available">Visible in app</option>
                            <option value="Hidden" <?= $edit['status'] === 'Hidden' ? 'selected' : '' ?>>Hidden from app
                            </option>
                        </select>
                    </div>
                    <div class="form-group full-width"><label>Current Cover</label>
                        <div class="current-cover-preview">
                            <img src="<?= e($edit['cover_image']) ?>"
                                style="width:50px;height:65px;object-fit:cover;border-radius:6px;">
                            <span><?= e(basename($edit['cover_image'])) ?></span>
                        </div>
                        <label>Upload New Cover (optional)</label>
                        <div class="file-upload-wrapper"><input type="file" name="cover_image" accept="image/*"></div>
                    </div>
                    <div class="form-group full-width"><label>Description</label><textarea name="description"
                            rows="3"><?= e($edit['description']) ?></textarea></div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn-secondary" data-close>Cancel</button>
                    <button type="submit" class="btn-primary-submit">Save Changes</button>
                </div>
            </form>
        </div>
    </div>
<?php } ?>