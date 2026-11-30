<?php
session_start();

$modules = [
    [
        "key"=>"letter",
        "title"=>"e-Letter",
        "icon"=>"fa-envelope",
        "count"=>41,
        "items"=>[
            ["Agreement",15],
            ["Internal Memo",2],
            ["Letterhead",12],
            ["Minute of Meeting",7],
            ["Power of Attorney",2],
            ["Proposal",1],
            ["Statement Letter",1]
        ]
    ],
    [
        "key"=>"form",
        "title"=>"e-Form",
        "icon"=>"fa-file-lines",
        "count"=>8,
        "items"=>[
            ["Operational",2],
            ["Cash Receipt",2],
            ["Settlement",2],
            ["Attendance Approval",2]
        ]
    ],
    [
        "key"=>"booking",
        "title"=>"e-Booking",
        "icon"=>"fa-calendar-check",
        "count"=>0,
        "items"=>[]
    ],
    [
        "key"=>"delivery",
        "title"=>"e-Delivery",
        "icon"=>"fa-box",
        "count"=>0,
        "items"=>[]
    ],
    [
        "key"=>"library",
        "title"=>"e-Library",
        "icon"=>"fa-book-open",
        "count"=>0,
        "items"=>[]
    ]
];

$active="toffice";
?>

<!DOCTYPE html>
<html>
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">

<title>T-Office</title>

<link rel="stylesheet"
href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">

<link href="https://fonts.googleapis.com/css2?family=Figtree:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">

<style>

:root{
    --plum:#2F2131;
    --gold:#2F2131;
}

*{
    box-sizing:border-box;
}

body{
    margin:0;
    padding:24px;
    padding-bottom:120px;

    font-family: "Figtree", system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif;

    background:
      radial-gradient(circle at 86% 5%, rgba(47,33,49,.22), transparent 38%),
      radial-gradient(circle at 14% 16%, rgba(47, 33, 49, 0.14), transparent 36%),
      linear-gradient(165deg,#FFFFFF 0%,#FFFFFF 55%,#FFFFFF 100%);
}

.page-title{
    text-align:center;
    font-family: "Figtree", system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif;
    font-size:48px;
    color:var(--plum);
    margin-bottom:8px;
}

.page-subtitle{
    text-align:center;
    color:#6b6670;
    margin-bottom:30px;
}

.board-grid{
    display:grid;
    grid-template-columns:repeat(auto-fit,minmax(350px,1fr));
    gap:20px;
}

.board{
    overflow:hidden;

    border-radius:28px;

    background:
       linear-gradient(
         145deg,
         rgba(255,255,255,.55),
         rgba(255,255,255,.15)
       );

    backdrop-filter:blur(20px);

    border:1px solid rgba(255,255,255,.9);

    box-shadow:
       0 20px 40px rgba(47,33,49,.10),
       inset 0 1px 1px rgba(255,255,255,.95);
}

.board-header{
    display:flex;
    justify-content:space-between;
    align-items:center;

    padding:18px 22px;

    background:
      linear-gradient(
      145deg,
      rgba(47,33,49,.95),
      rgba(47,33,49,.85)
      );

    color:white;
}

.module-title{
    display:flex;
    align-items:center;
    gap:12px;

    font-weight:700;
}

.module-title i{
    color:var(--gold);
}

.badge{
    background:var(--gold);
    color:white;
    min-width:35px;
    text-align:center;

    padding:6px 10px;
    border-radius:999px;
    font-size:12px;
    font-weight:700;
}

.board-body{
    padding:20px;
}

.task-row{
    display:flex;
    justify-content:space-between;

    padding:12px 0;

    border-bottom:1px solid rgba(47,33,49,.08);
}

.task-row:last-child{
    border-bottom:none;
}

.task-link{
    color:var(--plum);
    text-decoration:none;
}

.task-link:hover{
    color:var(--gold);
}

.task-count{
    color:#4361ee;
    font-weight:600;
}

.empty{
    color:#888;
    padding:12px 0;
}

.detail-btn{
    display:block;
    width:100%;

    margin-top:18px;

    text-align:center;
    text-decoration:none;

    padding:12px;

    border-radius:18px;

    background:
      linear-gradient(
      145deg,
      rgba(47,33,49,.92),
      rgba(47,33,49,.82)
      );

    color:white;
    font-weight:700;
}

.detail-btn:hover{
    opacity:.95;
}

</style>

</head>

<body>

<div class="page-header">

    <div class="header-text">
        <h1>T-Office</h1>
    </div>

</div>

<div class="board-grid">

<?php foreach($modules as $module): ?>

<div class="board">

    <div class="board-header">

        <div class="module-title">
            <i class="fa-solid <?= $module['icon'] ?>"></i>
            <?= $module['title'] ?>
        </div>

        <div class="badge">
            <?= $module['count'] ?>
        </div>

    </div>

    <div class="board-body">

        <?php if(count($module['items']) > 0): ?>

            <?php foreach($module['items'] as $item): ?>

            <div class="task-row">

                <span><?= $item[0] ?></span>

                <span class="task-count">
                    <?= $item[1] ?>
                </span>

            </div>

            <?php endforeach; ?>

        <?php else: ?>

            <div class="empty">
                There is nothing for now
            </div>

        <?php endif; ?>

        <a class="detail-btn"
           href="office_detail.php?module=<?= $module['key'] ?>">
           View Details
        </a>

    </div>

</div>

<?php endforeach; ?>

</div>

<?php include("bottom-nav.html"); ?>

</body>
</html>