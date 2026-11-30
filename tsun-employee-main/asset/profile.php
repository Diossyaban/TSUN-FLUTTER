<?php
session_start();
require 'db.php';

if (!isset($_SESSION['email'])) {
  header("Location: index.html");
  exit;
}

$email = $_SESSION['email'];

$query = $conn->prepare("
  SELECT 
    l.username,
    l.fullname,
    l.email,
    l.m_employee_id,
    m.m_division_name,
    t.by_employee_username,
    t.by_employee_id,
    t.by_employee_fullname,
    t.by_employee_level,
    t.by_employee_email
  FROM m_login l
  LEFT JOIN m_division m ON l.m_division_id = m.m_division_id
  LEFT JOIN m_mapping_disposition t ON m.m_division_id = t.m_division_id
  WHERE l.email = ?
");
$query->bind_param("s", $email);
$query->execute();
$result = $query->get_result();

$user = null;
$atasanList = [];
while ($row = $result->fetch_assoc()) {
  if (!$user) {
    $user = [
      'username' => $row['username'],
      'fullname' => $row['fullname'],
      'email' => $row['email'],
      'm_employee_id' => $row['m_employee_id'],
      'm_division_name' => $row['m_division_name']
    ];
  }

  // Cek jika data atasan ada
  if ($row['by_employee_username']) {
    $atasanList[] = [
      'username' => $row['by_employee_username'],
      'fullname' => $row['by_employee_fullname'],
      'level' => $row['by_employee_level'],
      'email' => $row['by_employee_email']
    ];
  }
}
?>
<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <title>Profil</title>
  <script src="https://cdn.tailwindcss.com"></script>
  <link href="https://fonts.googleapis.com/css2?family=Figtree:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
  <style>
    body,
    .font-sans {
      font-family: "Figtree", system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif !important;
    }
  </style>
</head>
<body class="bg-gray-100 p-4 font-sans">
  <div class="max-w-xl mx-auto bg-white rounded-xl shadow-lg p-6">
    <div class="flex items-center space-x-4 mb-6">
      <img src="https://cdn-icons-png.flaticon.com/512/2922/2922510.png" alt="Profile" class="w-16 h-16 rounded-full">
      <div>
        <h2 class="text-xl font-bold"><?= htmlspecialchars($user['fullname']) ?></h2>
        <p class="text-sm text-gray-500"><?= htmlspecialchars($user['email']) ?></p>
      </div>
    </div>

    <div class="space-y-2">
      <div><strong>Username:</strong> <?= htmlspecialchars($user['username']) ?></div>
      <div><strong>Employee ID:</strong> <?= htmlspecialchars($user['m_employee_id']) ?></div>
      <div><strong>Divisi:</strong> <?= htmlspecialchars($user['m_division_name']) ?></div>
    </div>

    <?php if (count($atasanList)): ?>
      <div class="mt-6 border-t pt-4">
        <h3 class="text-lg font-semibold text-blue-700 mb-2">Daftar Atasan</h3>
        <?php foreach ($atasanList as $atasan): ?>
          <div class="p-3 bg-gray-50 border rounded-md mb-2">
            <div class="font-semibold"><?= htmlspecialchars($atasan['fullname']) ?></div>
            <div class="text-sm text-gray-600"><?= htmlspecialchars($atasan['level']) ?></div>
            <div class="text-sm text-gray-500"><?= htmlspecialchars($atasan['email']) ?></div>
          </div>
        <?php endforeach; ?>
      </div>
    <?php endif; ?>

    <div class="mt-4 text-center">
      <a href="dashboard.php" class="text-sm text-blue-600 hover:underline">← Kembali ke Dashboard</a>
    </div>
  </div>
</body>
</html>
