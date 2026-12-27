<?php
// PAGE: Categories - add / rename / delete. The app's category strip is built from this table.
$icons = ['computer', 'restaurant', 'auto_stories', 'dark_mode', 'flight', 'auto_awesome', 'school', 'self_improvement'];
$cats = mysqli_query($conn, "SELECT c.*, (SELECT COUNT(*) FROM booksdata b WHERE b.category_id = c.category_id) AS books
    FROM categories c ORDER BY c.category_name");

$editCat = null;
if (isset($_GET['edit_cat'])) {
    $id = (int) $_GET['edit_cat'];
    $st = $conn->prepare("SELECT * FROM categories WHERE category_id = ?");
    $st->bind_param("i", $id);
    $st->execute();
    $editCat = $st->get_result()->fetch_assoc();
}
function icon_options($icons, $sel = '')
{
    foreach ($icons as $i)
        echo "<option value='$i' " . ($sel === $i ? 'selected' : '') . ">$i</option>";
}
?>
<h1>Categories</h1>
<p class="section-subtitle">These appear as the round icons on the app's home screen.</p>
<div class="book-actions-bar">
    <button class="btn-add-book" data-open="addCategoryModal"><i class="fa-solid fa-plus"></i> Add Category</button>
</div>

<div class="dashboard_card_block">
    <table class="data-table">
        <thead>
            <tr>
                <th>ID</th>
                <th>Name</th>
                <th>App icon</th>
                <th>Books</th>
                <th>Actions</th>
            </tr>
        </thead>
        <tbody>
            <?php while ($c = mysqli_fetch_assoc($cats)) { ?>
                <tr>
                    <td>#<?= $c['category_id'] ?></td>
                    <td><?= e($c['category_name']) ?></td>
                    <td><code><?= e($c['icon_name']) ?></code></td>
                    <td><?= (int) $c['books'] ?></td>
                    <td class="row-actions">
                        <a class="mini-btn" href="dashboard.php?section=categories&edit_cat=<?= $c['category_id'] ?>"><i
                                class="fa-solid fa-pen"></i> Edit</a>
                        <form method="POST" onsubmit="return confirm('Delete this category?');" style="display:inline;">
                            <input type="hidden" name="action" value="delete_category">
                            <input type="hidden" name="category_id" value="<?= $c['category_id'] ?>">
                            <button class="mini-btn mini-danger"><i class="fa-solid fa-trash"></i> Delete</button>
                        </form>
                    </td>
                </tr>
            <?php } ?>
        </tbody>
    </table>
</div>

<div id="addCategoryModal" class="modal-overlay" style="display:none;">
    <div class="modal-content">
        <div class="modal-header">
            <h2>Add Category</h2><button class="close-modal-x" data-close>&times;</button>
        </div>
        <form method="POST" class="modal-form">
            <input type="hidden" name="action" value="add_category">
            <div class="form-grid">
                <div class="form-group"><label>Name*</label><input type="text" name="category_name" required></div>
                <div class="form-group"><label>App icon</label><select
                        name="icon_name"><?php icon_options($icons); ?></select></div>
            </div>
            <div class="modal-footer">
                <button type="button" class="btn-secondary" data-close>Cancel</button>
                <button type="submit" class="btn-primary-submit">Save</button>
            </div>
        </form>
    </div>
</div>

<?php if ($editCat) { ?>
    <div class="modal-overlay" style="display:flex;" data-redirect="dashboard.php?section=categories">
        <div class="modal-content">
            <div class="modal-header">
                <h2>Edit Category</h2><button class="close-modal-x" data-close>&times;</button>
            </div>
            <form method="POST" class="modal-form">
                <input type="hidden" name="action" value="update_category">
                <input type="hidden" name="category_id" value="<?= $editCat['category_id'] ?>">
                <div class="form-grid">
                    <div class="form-group"><label>Name*</label><input type="text" name="category_name"
                            value="<?= e($editCat['category_name']) ?>" required></div>
                    <div class="form-group"><label>App icon</label><select
                            name="icon_name"><?php icon_options($icons, $editCat['icon_name']); ?></select></div>
                </div>
                <div class="modal-footer">
                    <button type="button" class="btn-secondary" data-close>Cancel</button>
                    <button type="submit" class="btn-primary-submit">Save Changes</button>
                </div>
            </form>
        </div>
    </div>
<?php } ?>