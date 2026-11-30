<?php
require 'db.php';

$username = $_POST['username'];
$password = $_POST['password'];
$fullname = $_POST['fullname'];
$email    = $_POST['email'];

$check = $conn->prepare("SELECT id FROM m_login WHERE username = ? OR email = ?");
$check->bind_param("ss", $username, $email);
$check->execute();
$check->store_result();

if ($check->num_rows > 0) {
    echo "Username or email already registered!";
} else {
    $stmt = $conn->prepare("INSERT INTO m_login (username, password, fullname, email) VALUES (?, ?, ?, ?)");
    $stmt->bind_param("ssss", $username, $password, $fullname, $email);
    if ($stmt->execute()) {
        echo "success";
    } else {
        echo "error";
    }
}
?>