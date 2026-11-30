<?php
// submit_absen.php
date_default_timezone_set('Asia/Jakarta');
session_start();
require 'db.php';

if (!isset($_SESSION['email'])) {
  http_response_code(401);
  echo json_encode(['success'=>false,'message'=>'Unauthorized']);
  exit;
}

$email      = $_SESSION['email'];
$lat        = $_POST['lat'] ?? null;
$lng        = $_POST['lng'] ?? null;
$waktu      = $_POST['waktu'] ?? null;       // HH:MM
$keterangan = $_POST['keterangan'] ?? '';
$fotoData   = $_POST['foto'] ?? '';

if ($lat === null || $lng === null || !$waktu || !$fotoData) {
  echo json_encode(['success'=>false,'message'=>'Incomplete data']);
  exit;
}

// decode & simpan foto (sama seperti sebelumnya)…
if (preg_match('/^data:image\/(\w+);base64,/', $fotoData, $type)) {
  $ext    = strtolower($type[1]);
  $base64 = substr($fotoData, strpos($fotoData, ',')+1);
  $bin    = base64_decode($base64);
} else {
  echo json_encode(['success'=>false,'message'=>'Invalid image data']);
  exit;
}
$uploadDir = __DIR__.'/uploads';
if (!is_dir($uploadDir)) mkdir($uploadDir,0755,true);
$filename = 'absen_'.time() . '_'.bin2hex(random_bytes(5)).".{$ext}";
file_put_contents("$uploadDir/$filename", $bin);

// waktu database: tanggal hari ini + jam input
$date     = date('Y-m-d');
$datetime = date('Y-m-d H:i:s', strtotime("$date $waktu"));
// timestamp untuk created_at
$dt       = new DateTime("now", new DateTimeZone('Asia/Jakarta'));
$timestamp= $dt->format('Y-m-d H:i:s');

$device   = $_SERVER['HTTP_USER_AGENT'];
$status   = 'Masuk';
$fotoPath = "uploads/$filename";

// siapkan statement dengan placeholder untuk created_at
$stmt = $conn->prepare("
  INSERT INTO absen_log 
    (email, waktu, lat, lng, status, device, keterangan, foto_path, created_at)
  VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?)
");
$stmt->bind_param(
  "ssddsssss",
  $email,
  $datetime,
  $lat,
  $lng,
  $status,
  $device,
  $keterangan,
  $fotoPath,
  $timestamp
);

if ($stmt->execute()) {
  echo json_encode(['success'=>true,'message'=>'Absen berhasil']);
} else {
  echo json_encode(['success'=>false,'message'=>'DB Error: '.$stmt->error]);
}
