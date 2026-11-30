<?php

date_default_timezone_set('Asia/Jakarta');

session_start();

require 'db.php';

header('Content-Type: application/json');

if (!isset($_SESSION['email'])) {

    echo json_encode([
        'success' => false,
        'icon'    => 'error',
        'title'   => 'Session Expired',
        'message' => 'Please login again.'
    ]);

    exit;
}

$email      = $_SESSION['email'];
$lat        = $_POST['lat'] ?? '';
$lng        = $_POST['lng'] ?? '';
$waktu      = $_POST['waktu'] ?? '';
$status     = $_POST['status'] ?? '';
$device     = $_POST['device'] ?? '';
$keterangan = $_POST['keterangan'] ?? '';
$fotoData   = $_POST['foto'] ?? '';

if (
    !$lat ||
    !$lng ||
    !$waktu ||
    !$status ||
    !$device ||
    !$fotoData
) {

    echo json_encode([
        'success' => false,
        'icon'    => 'warning',
        'title'   => 'Incomplete Data',
        'message' => 'Please complete all attendance information.'
    ]);

    exit;
}

/*
|--------------------------------------------------------------------------
| Photo Processing
|--------------------------------------------------------------------------
*/

if (
    preg_match(
        '/^data:image\/(\w+);base64,/',
        $fotoData,
        $matches
    )
) {

    $extension = strtolower($matches[1]);

    $uploadDir = __DIR__ . '/uploads';

    if (!is_dir($uploadDir)) {
        mkdir($uploadDir, 0755, true);
    }

    $base64 = substr(
        $fotoData,
        strpos($fotoData, ',') + 1
    );

    $binary = base64_decode($base64);

    if ($binary === false) {

        echo json_encode([
            'success' => false,
            'icon'    => 'error',
            'title'   => 'Photo Error',
            'message' => 'Invalid image format.'
        ]);

        exit;
    }

    $filename =
        'absen_' .
        date('Ymd_His') .
        '_' .
        bin2hex(random_bytes(4)) .
        '.' .
        $extension;

    $fullPath = $uploadDir . '/' . $filename;

    file_put_contents($fullPath, $binary);

    $dbPhotoPath = 'uploads/' . $filename;

} else {

    echo json_encode([
        'success' => false,
        'icon'    => 'error',
        'title'   => 'Photo Error',
        'message' => 'Invalid image data.'
    ]);

    exit;
}

/*
|--------------------------------------------------------------------------
| Save Attendance
|--------------------------------------------------------------------------
*/

$stmt = $conn->prepare("
    INSERT INTO absen_log
    (
        email,
        waktu,
        lat,
        lng,
        status,
        device,
        keterangan,
        foto_path
    )
    VALUES
    (
        ?, ?, ?, ?, ?, ?, ?, ?
    )
");

$stmt->bind_param(
    "ssddssss",
    $email,
    $waktu,
    $lat,
    $lng,
    $status,
    $device,
    $keterangan,
    $dbPhotoPath
);

if ($stmt->execute()) {

    echo json_encode([
        'success' => true,
        'icon'    => 'success',
        'title'   => 'Attendance Recorded',
        'message' => 'Your attendance has been successfully submitted.'
    ]);

} else {

    echo json_encode([
        'success' => false,
        'icon'    => 'error',
        'title'   => 'Save Failed',
        'message' => $stmt->error
    ]);
}