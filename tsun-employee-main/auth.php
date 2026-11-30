

<?php
session_start();
require 'db.php';

$data = json_decode(file_get_contents("php://input"), true);
$email = $data['email'] ?? '';
$password = $data['password'] ?? '';



$stmt = $conn->prepare("SELECT * FROM m_login WHERE email = ? AND password = ?");
$stmt->bind_param("ss", $email, $password);
$stmt->execute();
$result = $stmt->get_result();

if ($result->num_rows === 1) {
  $user = $result->fetch_assoc();

  // Simpan ke session
  $_SESSION['email'] = $user['email'];
  $_SESSION['fullname'] = $user['fullname'];

  echo json_encode([
    "success" => true,
    "fullname" => $user['fullname']
  ]);
} else {
  echo json_encode([
    "success" => false,
    "message" => "Invalid email or password."
  ]);
}
?>
