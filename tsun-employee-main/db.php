<?php
$host = "192.168.0.3";
$user = "root";
$pass = "113333555555";
$db   = "tsundb";


$conn = new mysqli($host, $user, $pass, $db);
if ($conn->connect_error) {
    die("Connection failed: " . $conn->connect_error);
}
?>