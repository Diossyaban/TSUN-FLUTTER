<?php
session_start();
require 'db.php';
include('bottom-nav.html');

if (!isset($_SESSION['email'])) {
  header("Location: index.html");
  exit;
}

$email = $_SESSION['email'];

// Ambil bulan dan tahun saat ini
$currentMonth = date('m');
$currentYear  = date('Y');

// Query per bulan & tahun
$query = $conn->prepare("SELECT * FROM absen_log WHERE email COLLATE utf8mb4_general_ci = ? AND MONTH(waktu) = ? AND YEAR(waktu) = ? ORDER BY waktu DESC");
$query->bind_param("sii", $email, $currentMonth, $currentYear);
$query->execute();
$result = $query->get_result();

$absens = [];
while ($row = $result->fetch_assoc()) {
  $week = date('W', strtotime($row['waktu']));
  $absens[$week][] = $row;
}
?>
<?php

?>
<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8">
  <title>Riwayat Absen</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <style>
@import url('https://fonts.googleapis.com/css2?family=Figtree:wght@300;400;500;600;700;800&display=swap');

:root{
    --bg-base:#FFFFFF;
    --plum:#2F2131;
    --plum-rich:#2F2131;
    --gold:#2F2131;
}

*{
    box-sizing:border-box;
}

html,
body{
    min-height:100%;
}

body{
    margin:0;
    padding:24px 18px 120px;

    font-family: "Figtree", system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif;
    color:var(--plum);

    background:
      radial-gradient(circle at 86% 5%, rgba(47,33,49,.22), transparent 38%),
      radial-gradient(circle at 14% 16%, rgba(47, 33, 49, 0.14), transparent 36%),
      radial-gradient(circle at 18% 58%, rgba(47,33,49,.14), transparent 44%),
      radial-gradient(circle at 82% 88%, rgba(47,33,49,.24), transparent 42%),
      linear-gradient(165deg,#FFFFFF 0%,#FFFFFF 55%,#FFFFFF 100%);
}

body::before,
body::after{
    content:"";
    position:fixed;
    border-radius:50%;
    pointer-events:none;
    z-index:0;
    filter:blur(44px);
}

body::before{
    width:260px;
    height:260px;
    top:-40px;
    left:15%;
    background:rgba(47,33,49,.26);
}

body::after{
    width:300px;
    height:300px;
    bottom:-50px;
    right:12%;
    background:rgba(47,33,49,.28);
}

.page-container{
    position:relative;
    z-index:1;
    max-width:700px;
    margin:auto;
}

.page-title{
    margin:0 0 18px;

    font-family: "Figtree", system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif;
    font-size:42px;
    font-weight:700;
    text-align:center;

    color:var(--plum);
}

.download-btn{
    display:block;
    width:fit-content;

    margin:0 auto 24px;
    padding:14px 22px;

    text-decoration:none;
    font-weight:700;
    color:#FFFFFF;

    border-radius:20px;

    background:
        linear-gradient(
            145deg,
            rgba(47,33,49,.95),
            rgba(47,33,49,.82)
        );

    border:2px solid #FFFFFF;

    box-shadow:
        0 12px 26px rgba(47,33,49,.22),
        inset 0 1px 1px rgba(255,255,255,.35);
}

.card{
    margin-bottom:20px;
    padding:22px;

    border-radius:28px;

    background:
        linear-gradient(
            145deg,
            rgba(255,255,255,.54) 0%,
            rgba(255,255,255,.18) 100%
        );

    border:1px solid rgba(255,255,255,.80);

    box-shadow:
        0 18px 40px rgba(47,33,49,.10),
        inset 0 1px 1px rgba(255,255,255,.95);

    backdrop-filter:blur(20px);
    -webkit-backdrop-filter:blur(20px);
}

.card h3{
    margin-top:0;
    margin-bottom:18px;

    color:var(--plum);

    font-family: "Figtree", system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif;
    font-size:30px;

    border-bottom:1px solid rgba(47,33,49,.08);
    padding-bottom:10px;
}

.absen-row{
    padding:12px 0;
    border-bottom:1px solid rgba(47,33,49,.08);
}

.absen-row:last-child{
    border-bottom:none;
}

.absen-row b{
    display:block;
    color:var(--plum);
    font-size:14px;
    margin-bottom:4px;
}

.absen-row small{
    display:block;
    color:#726B74;
    margin-top:3px;
}

.empty-state{
    text-align:center;

    padding:40px 20px;

    border-radius:28px;

    background:
        linear-gradient(
            145deg,
            rgba(255,255,255,.54),
            rgba(255,255,255,.18)
        );

    border:1px solid rgba(255,255,255,.75);

    backdrop-filter:blur(18px);
}
</style>
</head>
<body>
  <h2>Riwayat Absen Bulan <?= date('F Y') ?></h2>
  <a href="download_absen.php" class="download-btn">⬇ Download Bulan Ini</a>

  <?php if (empty($absens)): ?>
    <p>Tidak ada data absen bulan ini.</p>
  <?php else: ?>
    <?php foreach ($absens as $week => $data): ?>
      <div class="card">
        <h3>Minggu ke-<?= $week ?></h3>
        <?php foreach ($data as $absen): ?>
          <div class="absen-row">
            <b><?= htmlspecialchars($absen['status']) ?></b>
            <small><?= date('d M Y H:i', strtotime($absen['waktu'])) ?></small>
            <small><?= htmlspecialchars($absen['keterangan']) ?></small>
          </div>
        <?php endforeach; ?>
      </div>
    <?php endforeach; ?>
  <?php endif; ?>
</body>
</html>
