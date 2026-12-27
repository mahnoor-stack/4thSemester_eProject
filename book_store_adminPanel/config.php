<?php
// ADMIN LOGIN PROCESSOR (login.php posts the form here)
session_start();
include "connection.php";

if (isset($_POST['login'])) {
    $email = trim($_POST['email']);
    $password = $_POST['password']; 

    $st = $conn->prepare("SELECT id, name, email, password FROM admin_login WHERE email = ?");
    $st->bind_param("s", $email);
    $st->execute();
    $row = $st->get_result()->fetch_assoc();

    $ok = false;
    if ($row) {
        if (password_verify($password, $row['password'])) {
            $ok = true;                                   // already hashed
        } elseif (hash_equals($row['password'], $password)) {
            $ok = true;                                   // old plain-text password
            $hash = password_hash($password, PASSWORD_DEFAULT);
            $up = $conn->prepare("UPDATE admin_login SET password = ? WHERE id = ?");
            $up->bind_param("si", $hash, $row['id']);
            $up->execute();                               // upgrade it to a hash
        }
    }

    if ($ok) {
        session_regenerate_id(true);
        $_SESSION['email'] = $row['email'];
        $_SESSION['name'] = $row['name'];
        header("Location: dashboard.php");
        exit();
    }
    header("Location: login.php?error=1");
    exit();
}
header("Location: login.php");
