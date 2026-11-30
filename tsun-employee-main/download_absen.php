<?php
session_start();
require 'db.php';

if (!isset($_SESSION['email'])) {
    header("Location: index.html");
    exit;
}

$email = $_SESSION['email'];
$currentMonth = date('m');
$currentYear  = date('Y');

header('Content-Type: text/csv; charset=utf-8');
header('Content-Disposition: attachment; filename=absen_' . $currentYear . '_' . $currentMonth . '.csv');

$output = fopen('php://output', 'w');

// Header kolom CSV
fputcsv($output, ['Tanggal & Waktu', 'Status', 'Keterangan', 'Latitude', 'Longitude', 'Device', 'Foto']);

// Ambil data dari database
$query = $conn->prepare("SELECT waktu, status, keterangan, lat, lng, device, foto_path FROM absen_log WHERE email COLLATE utf8mb4_general_ci = ? AND MONTH(waktu) = ? AND YEAR(waktu) = ? ORDER BY waktu ASC");
$query->bind_param("sii", $email, $currentMonth, $currentYear);
$query->execute();
$result = $query->get_result();

while ($row = $result->fetch_assoc()) {
    fputcsv($output, [
        date('Y-m-d H:i:s', strtotime($row['waktu'])),
        $row['status'],
        $row['keterangan'],
        $row['lat'],
        $row['lng'],
        $row['device'],
        $row['foto_path']
    ]);
}

fclose($output);
exit;
?>
