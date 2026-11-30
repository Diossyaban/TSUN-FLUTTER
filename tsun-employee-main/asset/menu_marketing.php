<?php
session_start();
if (!isset($_SESSION['email'])) {
  header("Location: index.html");
  exit;
}
require 'db.php';
$fullname = $_SESSION['fullname'];
// include header and bottom nav as needed
include 'header.php';
?>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Submenu e-Marketing</title>
  <link href="https://fonts.googleapis.com/css2?family=Figtree:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css" crossorigin="anonymous" />
  <style>
    body { margin:0; font-family: "Figtree", system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif; background:#FFFFFF; padding-bottom:80px; }
    .container { max-width:800px; margin:1rem auto; background:#fff; border-radius:1rem; padding:1.5rem; box-shadow:0 4px 10px rgba(0,0,0,0.1); }
    .container h2 { margin-top:0; color:#0d47a1; }
    .grid { display:grid; grid-template-columns:repeat(auto-fill,minmax(120px,1fr)); gap:1rem; margin-top:1rem; }
    .card { background:white; border-radius:0.75rem; box-shadow:0 2px 6px rgba(0,0,0,0.1); text-align:center; padding:1rem; cursor:pointer; transition:transform .2s; }
    .card:hover { transform:translateY(-4px); }
    .card .icon { font-size:2rem; color:#0097b2; margin-bottom:0.5rem; }
    .card span { display:block; font-size:0.85rem; color:#333; }
    .bottom-nav {
    position: fixed;
    bottom: 0;
    left: 0;
    width: 100%;
    background: white;
    display: flex;
    justify-content: space-around;
    align-items: center;
    padding: 0.5rem 0;
    box-shadow: 0 -2px 6px rgba(0, 0, 0, 0.1);
    border-top-left-radius: 1rem;
    border-top-right-radius: 1rem;
    z-index: 999;
  }

  .bottom-nav div {
    text-align: center;
    font-size: 0.75rem;
    color: #333;
  }

  .bottom-nav div .icon {
    font-size: 1.6rem;
    margin-bottom: 0.2rem;
  }

  .center-btn {
    background: #0097b2;
    color: white;
    width: 60px;
    height: 60px;
    border-radius: 50%;
    display: flex;
    justify-content: center;
    align-items: center;
    font-size: 1.5rem;
    box-shadow: 0 4px 12px rgba(0, 0, 0, 0.2);
    margin-top: -30px;
    cursor: pointer;
  }

  .bottom-nav div:hover {
    color: #ff2929ed;
  }
  </style>
</head>
<body>
  <div class="container">
    <h2>Submenu e-Marketing</h2>
    <div class="grid">
      <div class="card" onclick="location.href='activity.php'">
        <i class="card icon fa-solid fa-magnet"></i>
        <span>Aktivitas Marketing</span>
      </div>
      <div class="card" onclick="location.href='absen_marketing.php'">
        <i class="card icon fa-solid fa-envelope-open-text"></i>
        <span>Absensi</span>
      </div>
      <div class="card" onclick="location.href='absen_history.php'">
        <i class="card icon fa-brands fa-facebook-f"></i>
        <span>Riwayat Absensi</span>
      </div>
      <div class="card" onclick="location.href='content_management.php'">
        <i class="card icon fa-solid fa-file-alt"></i>
        <span>Content Mgmt</span>
      </div>
      <div class="card" onclick="location.href='analytics.php'">
        <i class="card icon fa-solid fa-chart-line"></i>
        <span>Analytics</span>
      </div>
      <div class="card" onclick="location.href='budgeting.php'">
        <i class="card icon fa-solid fa-wallet"></i>
        <span>Budgeting</span>
      </div>
    </div>
  </div>

<?php include 'bottom-nav.html'; ?>
</body>
</html>
