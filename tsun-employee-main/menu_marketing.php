<?php

session_start();

if (!isset($_SESSION['email'])) {
    header("Location: index.html");
    exit;
}

require 'db.php';

$fullname = $_SESSION['fullname'] ?? '';

$active = '';

$menus = [

    [
        'icon' => 'fa-magnet',
        'title' => 'Aktivitas',
        'url' => 'activity.php'
    ],

    [
        'icon' => 'fa-envelope-open-text',
        'title' => 'Absensi',
        'url' => 'absen_marketing.php'
    ],

    [
        'icon' => 'fa-clock-rotate-left',
        'title' => 'Riwayat',
        'url' => 'absen_history.php'
    ],

    [
        'icon' => 'fa-file-lines',
        'title' => 'Konten',
        'url' => 'content_management.php'
    ],

    [
        'icon' => 'fa-chart-line',
        'title' => 'Analytics',
        'url' => 'analytics.php'
    ],

    [
        'icon' => 'fa-wallet',
        'title' => 'Budgeting',
        'url' => 'budgeting.php'
    ]

];

?>

<!DOCTYPE html>
<html lang="en">

<head>

<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>e-Marketing</title>

<link href="https://fonts.googleapis.com/css2?family=Figtree:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">

<link rel="stylesheet"
href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">

<style>

:root{
    --plum:#2F2131;
    --plum-rich:#2F2131;
    --gold:#2F2131;
}

*{
    box-sizing:border-box;
}

body{
    margin:0;
    padding:20px;
    padding-bottom:120px;

    font-family: "Figtree", system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif;

    background:
      radial-gradient(circle at 86% 5%, rgba(47,33,49,.22), transparent 38%),
      radial-gradient(circle at 14% 16%, rgba(47, 33, 49, 0.14), transparent 36%),
      radial-gradient(circle at 18% 58%, rgba(47,33,49,.14), transparent 44%),
      radial-gradient(circle at 82% 88%, rgba(47,33,49,.24), transparent 42%),
      linear-gradient(
          165deg,
          #FFFFFF 0%,
          #FFFFFF 55%,
          #FFFFFF 100%
      );
}

.page-header{
    display:flex;
    justify-content:space-between;
    align-items:center;

    margin-bottom:24px;
}

.page-title{
    margin:0;
    font-size:2rem;
    font-weight:800;
    color:var(--plum);
}

.page-subtitle{
    margin-top:6px;
    color:#726B74;
}

.header-icon{

    width:58px;
    height:58px;

    border-radius:18px;

    display:flex;
    align-items:center;
    justify-content:center;

    color:#FFFFFF;

    font-size:22px;

    background:
        linear-gradient(
            145deg,
            rgba(47,33,49,.95),
            rgba(47,33,49,.82)
        );

    border:2px solid #FFFFFF;

    box-shadow:
        0 10px 25px rgba(47,33,49,.25);
}

.glass-card{

    border-radius:30px;

    padding:24px;

    background:
        linear-gradient(
            145deg,
            rgba(255,255,255,.58),
            rgba(255,255,255,.18)
        );

    backdrop-filter:blur(22px);
    -webkit-backdrop-filter:blur(22px);

    border:1px solid rgba(255,255,255,.90);

    box-shadow:
        0 20px 40px rgba(47,33,49,.10),
        inset 0 1px 1px rgba(255,255,255,.95);
}

.section-title{
    margin:0 0 20px;

    color:var(--plum);

    font-weight:700;
    font-size:1.15rem;
}

.menu-grid{

    display:grid;

    grid-template-columns:
        repeat(auto-fill,minmax(130px,1fr));

    gap:18px;
}

.menu-item{

    cursor:pointer;

    padding:20px 12px;

    border-radius:24px;

    text-align:center;

    background:
        linear-gradient(
            145deg,
            rgba(255,255,255,.75),
            rgba(255,255,255,.45)
        );

    border:1px solid rgba(255,255,255,.90);

    transition:.25s;

    box-shadow:
        0 10px 25px rgba(47,33,49,.06);
}

.menu-item:hover{

    transform:translateY(-4px);

    box-shadow:
        0 16px 32px rgba(47,33,49,.12);
}

.menu-icon{

    width:64px;
    height:64px;

    margin:0 auto 12px;

    display:flex;
    align-items:center;
    justify-content:center;

    border-radius:20px;

    color:#FFFFFF;

    font-size:24px;

    background:
        linear-gradient(
            145deg,
            rgba(47,33,49,.92),
            rgba(47,33,49,.82)
        );

    border:2px solid #FFFFFF;

    box-shadow:
        0 10px 25px rgba(47,33,49,.18);
}

.menu-title{

    color:var(--plum);

    font-size:.92rem;
    font-weight:700;

    line-height:1.3;
}

.welcome-card{

    margin-bottom:20px;

    border-radius:24px;

    padding:20px;

    background:
        linear-gradient(
            135deg,
            rgba(47,33,49,.92),
            rgba(47,33,49,.82)
        );

    color:white;

    box-shadow:
        0 16px 35px rgba(47,33,49,.25);
}

.welcome-title{
    font-weight:700;
    font-size:1rem;
}

.welcome-name{
    margin-top:6px;
    color:#2F2131;
    font-size:1.2rem;
    font-weight:700;
}

@media(max-width:480px){

    .page-title{
        font-size:1.7rem;
    }

    .menu-grid{
        grid-template-columns:
            repeat(2,1fr);
    }
}

</style>

</head>

<body>

<div class="page-header">

    <div>

        <h1 class="page-title">
            e-Marketing
        </h1>

        <div class="page-subtitle">
            Marketing Workspace
        </div>

    </div>

    <div class="header-icon">
        <i class="fas fa-bullhorn"></i>
    </div>

</div>

<div class="welcome-card">

    <div class="welcome-title">
        Welcome Back
    </div>

    <div class="welcome-name">
        <?= htmlspecialchars($fullname) ?>
    </div>

</div>

<div class="glass-card">

    <div class="section-title">
        Marketing Applications
    </div>

    <div class="menu-grid">

        <?php foreach($menus as $menu): ?>

        <div class="menu-item"
             onclick="window.location.href='<?= $menu['url'] ?>'">

            <div class="menu-icon">
                <i class="fas <?= $menu['icon'] ?>"></i>
            </div>

            <div class="menu-title">
                <?= $menu['title'] ?>
            </div>

        </div>

        <?php endforeach; ?>

    </div>

</div>

<?php include('bottom-nav.html'); ?>

</body>
</html>