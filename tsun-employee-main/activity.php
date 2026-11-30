<?php

require 'db.php';

session_start();

if (!isset($_SESSION['email'])) {
    header("Location: login.php");
    exit;
}

$activities = $conn->query(
    "SELECT * FROM m_activity ORDER BY id DESC"
);

$active = '';

?>

<!DOCTYPE html>
<html lang="en">

<head>

<meta charset="UTF-8">
<meta name="viewport"
      content="width=device-width, initial-scale=1.0">

<title>Activity</title>

<link href="https://fonts.googleapis.com/css2?family=Figtree:wght@300;400;500;600;700;800&display=swap"
      rel="stylesheet">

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
    color:var(--plum);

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

    color:var(--plum);

    font-size:2rem;
    font-weight:800;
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
    justify-content:center;
    align-items:center;

    font-size:22px;

    color:#FFFFFF;

    border:2px solid #FFFFFF;

    background:
      linear-gradient(
         145deg,
         rgba(47,33,49,.95),
         rgba(47,33,49,.82)
      );

    box-shadow:
      0 10px 25px rgba(47,33,49,.20);
}

.action-bar{

    display:flex;
    justify-content:flex-end;

    margin-bottom:20px;
}

.add-btn{

    text-decoration:none;

    padding:14px 20px;

    border-radius:18px;

    color:white;
    font-weight:700;

    background:
      linear-gradient(
         145deg,
         rgba(47,33,49,.95),
         rgba(47,33,49,.82)
      );

    border:2px solid #FFFFFF;

    box-shadow:
      0 12px 26px rgba(47,33,49,.18);
}

.summary-card{

    margin-bottom:20px;

    padding:20px;

    border-radius:24px;

    color:white;

    background:
      linear-gradient(
        145deg,
        rgba(47,33,49,.95),
        rgba(47,33,49,.82)
      );

    box-shadow:
      0 20px 40px rgba(47,33,49,.20);
}

.summary-title{
    font-size:.9rem;
    opacity:.9;
}

.summary-value{
    margin-top:8px;
    font-size:2rem;
    font-weight:800;
    color:var(--gold);
}

.activity-card{

    margin-bottom:18px;

    padding:20px;

    border-radius:30px;

    background:
        linear-gradient(
            145deg,
            rgba(255,255,255,.58),
            rgba(255,255,255,.18)
        );

    border:1px solid rgba(255,255,255,.90);

    backdrop-filter:blur(22px);
    -webkit-backdrop-filter:blur(22px);

    box-shadow:
        0 20px 40px rgba(47,33,49,.08),
        inset 0 1px 1px rgba(255,255,255,.95);
}

.activity-header{

    display:flex;
    justify-content:space-between;
    align-items:flex-start;

    gap:10px;

    margin-bottom:14px;
}

.activity-title{

    color:var(--plum);

    font-size:1.15rem;
    font-weight:700;
}

.activity-type{

    margin-top:4px;

    color:#726B74;
    font-size:.9rem;
}

.edit-btn{

    text-decoration:none;

    padding:8px 14px;

    border-radius:14px;

    color:white;

    font-size:12px;
    font-weight:700;

    background:var(--gold);
}

.detail-row{

    padding:10px 0;

    border-bottom:1px solid rgba(47,33,49,.08);
}

.detail-row:last-child{
    border-bottom:none;
}

.label{

    font-weight:700;

    color:var(--plum);
}

.value{

    color:#555;
}

.badge{

    display:inline-block;

    padding:5px 10px;

    border-radius:999px;

    font-size:11px;
    font-weight:700;

    background:
        rgba(47, 33, 49, .15);

    color:#2F2131;
}

.empty-state{

    padding:40px 20px;

    text-align:center;

    border-radius:30px;

    background:
        linear-gradient(
            145deg,
            rgba(255,255,255,.58),
            rgba(255,255,255,.18)
        );

    border:1px solid rgba(255,255,255,.9);

    backdrop-filter:blur(22px);
}

@media(max-width:480px){

    .page-title{
        font-size:1.75rem;
    }

    .activity-header{
        flex-direction:column;
    }

    .edit-btn{
        align-self:flex-start;
    }
}

</style>

</head>

<body>

<div class="page-header">

    <div>

        <h1 class="page-title">
            Marketing Activity
        </h1>

        <div class="page-subtitle">
            Prospect & Pipeline Management
        </div>

    </div>

    <div class="header-icon">
        <i class="fas fa-chart-line"></i>
    </div>

</div>

<div class="summary-card">

    <div class="summary-title">
        Total Activities
    </div>

    <div class="summary-value">
        <?= $activities->num_rows ?>
    </div>

</div>

<div class="action-bar">

    <a
        href="add_activity.php"
        class="add-btn">

        <i class="fas fa-plus"></i>
        Add Activity

    </a>

</div>

<?php if($activities->num_rows == 0): ?>

    <div class="empty-state">

        <h3>No Activity Found</h3>

        <p>
            Start by creating your first marketing activity.
        </p>

    </div>

<?php else: ?>

    <?php while($row = $activities->fetch_assoc()): ?>

        <div class="activity-card">

            <div class="activity-header">

                <div>

                    <div class="activity-title">
                        <?= htmlspecialchars($row['client_prospect_name']) ?>
                    </div>

                    <div class="activity-type">
                        <?= htmlspecialchars($row['type_of_business']) ?>
                    </div>

                </div>

                <a
                    href="edit_activity.php?id=<?= $row['id'] ?>"
                    class="edit-btn">

                    <i class="fas fa-pen"></i>
                    Edit

                </a>

            </div>

            <div class="detail-row">
                <span class="label">Class of Business</span><br>
                <span class="value"><?= $row['class_of_business'] ?></span>
            </div>

            <div class="detail-row">
                <span class="label">Producer</span><br>
                <span class="value"><?= $row['producer'] ?></span>
            </div>

            <div class="detail-row">
                <span class="label">Business Development</span><br>
                <span class="value"><?= $row['business_development'] ?></span>
            </div>

            <div class="detail-row">
                <span class="label">Estimated Premium</span><br>
                <span class="value">
                    <?= $row['curr'] ?>
                    <?= number_format($row['estimated_premium'],0) ?>
                </span>
            </div>

            <div class="detail-row">
                <span class="label">Brokerage</span><br>
                <span class="badge">
                    <?= $row['percent_brokerage'] ?>%
                </span>
            </div>

            <div class="detail-row">
                <span class="label">Status</span><br>

                <span class="badge">
                    <?= $row['status'] ?>
                </span>
            </div>

            <div class="detail-row">
                <span class="label">Proposal Status</span><br>
                <span class="value">
                    <?= $row['proposal_status'] ?>
                </span>
            </div>

            <div class="detail-row">
                <span class="label">
                    Closing Possibility
                </span><br>

                <span class="badge">
                    <?= $row['closing_possibility'] ?>%
                </span>
            </div>

            <div class="detail-row">
                <span class="label">
                    Effective Date
                </span><br>

                <span class="value">
                    <?= $row['effective_date'] ?>
                </span>
            </div>

            <div class="detail-row">
                <span class="label">
                    Remark
                </span><br>

                <span class="value">
                    <?= nl2br(htmlspecialchars($row['remark'])) ?>
                </span>
            </div>

        </div>

    <?php endwhile; ?>

<?php endif; ?>

<?php include('bottom-nav.html'); ?>

</body>
</html>