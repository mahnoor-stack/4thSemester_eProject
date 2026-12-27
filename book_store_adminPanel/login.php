<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Admin Login</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.7.2/css/all.min.css">
    <link rel="stylesheet" href="login.css">
</head>

<body>
    <div class="container">
        <div class="form-box login">
            <form action="config.php" method="post">
                <h1>Admin Login</h1>
                <?php if (isset($_GET['error'])) { ?>
                    <p style="color:#ef4444;text-align:center;font-weight:600;">Invalid admin email or password</p>
                <?php } ?>
                <div class="input-box">
                    <input type="email" placeholder="Email" name="email" required>
                    <i class="fa-solid fa-envelope"></i>
                </div>
                <div class="input-box">
                    <input type="password" placeholder="Password" name="password" required>
                    <i class="fa-solid fa-lock"></i>
                </div>
                <button type="submit" class="btn" name="login">Login</button>
            </form>
        </div>
    </div>
</body>

</html>