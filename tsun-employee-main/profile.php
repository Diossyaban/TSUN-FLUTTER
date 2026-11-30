<?php
$active = 'profile';

session_start();
require 'db.php';

if (!isset($_SESSION['email'])) {
    header("Location: index.html");
    exit;
}

$email = $_SESSION['email'];

$query = $conn->prepare("
    SELECT DISTINCT
      l.username,
      l.fullname,
      l.email,
      l.m_employee_id,
      m.m_division_name,
      t.pic_employee_username,
      t.pic_employee_id,
      t.pic_employee_fullname,
      t.pic_employee_level,
      t.pic_employee_email
    FROM m_login l
    INNER JOIN m_mapping_disposition t
        ON t.by_employee_username = l.username
    INNER JOIN m_division m
        ON t.m_division_id = m.m_division_id
    INNER JOIN m_login x
        ON x.username = t.pic_employee_username
       AND x.is_active = 1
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
            'username'          => $row['username'],
            'fullname'          => $row['fullname'],
            'email'             => $row['email'],
            'm_employee_id'     => $row['m_employee_id'],
            'm_division_name'   => $row['m_division_name']
        ];
    }

    if ($row['pic_employee_username']) {

        $atasanList[] = [
            'username'  => $row['pic_employee_username'],
            'fullname'  => $row['pic_employee_fullname'],
            'level'     => $row['pic_employee_level'],
            'email'     => $row['pic_employee_email']
        ];
    }
}
?>

<!DOCTYPE html>
<html lang="en">

<head>

<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>My Profile</title>

<link href="https://fonts.googleapis.com/css2?family=Figtree:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">

<link rel="stylesheet"
href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">

<style>

:root{
    --plum:#2F2131;
    --plum-rich:#2F2131;
    --gold:#2F2131;
    --bg:#FFFFFF;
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
    align-items:center;
    justify-content:center;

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
        0 10px 25px rgba(47,33,49,.25);
}

.profile-card{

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

.profile-top{
    text-align:center;
    margin-bottom:26px;
}

.avatar{

    width:96px;
    height:96px;

    border-radius:50%;

    margin:auto;

    display:flex;
    justify-content:center;
    align-items:center;

    font-size:34px;
    color:white;

    border:3px solid #FFFFFF;

    background:
        linear-gradient(
            145deg,
            rgba(47,33,49,.95),
            rgba(47,33,49,.82)
        );

    box-shadow:
        0 12px 30px rgba(47,33,49,.25);
}

.profile-name{
    margin-top:16px;
    color:var(--plum);
    font-size:1.45rem;
    font-weight:700;
}

.profile-email{
    color:#726B74;
    margin-top:5px;
}

.info-card{

    margin-bottom:12px;

    padding:16px;

    border-radius:18px;

    background:
        rgba(255,255,255,.55);

    border:1px solid rgba(255,255,255,.75);
}

.info-label{
    font-size:12px;
    text-transform:uppercase;
    color:#777;
    letter-spacing:.5px;
}

.info-value{
    margin-top:6px;
    color:var(--plum);
    font-weight:600;
}

.section-title{

    margin-top:28px;
    margin-bottom:14px;

    color:var(--plum);
    font-size:1.15rem;
    font-weight:700;
}

.manager-card{

    margin-bottom:12px;

    padding:16px;

    border-radius:18px;

    background:
        rgba(255,255,255,.55);

    border:1px solid rgba(255,255,255,.75);
}

.manager-name{
    font-weight:700;
    color:var(--plum);
}

.manager-level{

    display:inline-block;

    margin-top:6px;

    padding:4px 12px;

    border-radius:999px;

    background:
        rgba(47, 33, 49, .15);

    color:#2F2131;

    font-size:12px;
    font-weight:700;
}

.manager-email{
    margin-top:8px;
    color:#726B74;
    font-size:.9rem;
}

.footer-space{
    height:10px;
}

@media(max-width:480px){

    .page-title{
        font-size:1.7rem;
    }

    .profile-card{
        padding:20px;
    }
}

</style>

</head>

<body>

<div class="page-header">

    <div>

        <h1 class="page-title">
            My Profile
        </h1>

        <div class="page-subtitle">
            Employee Information
        </div>

    </div>

    <div class="header-icon">
        <i class="fas fa-user"></i>
    </div>

</div>

<div class="profile-card">

    <div class="profile-top">

        <div class="avatar">
            <i class="fas fa-user"></i>
        </div>

        <div class="profile-name">
            <?= htmlspecialchars($user['fullname']) ?>
        </div>

        <div class="profile-email">
            <?= htmlspecialchars($user['email']) ?>
        </div>

    </div>

    <div class="info-card">
        <div class="info-label">Username</div>
        <div class="info-value">
            <?= htmlspecialchars($user['username']) ?>
        </div>
    </div>

    <div class="info-card">
        <div class="info-label">Employee ID</div>
        <div class="info-value">
            <?= htmlspecialchars($user['m_employee_id']) ?>
        </div>
    </div>

    <div class="info-card">
        <div class="info-label">Division</div>
        <div class="info-value">
            <?= htmlspecialchars($user['m_division_name']) ?>
        </div>
    </div>

    <?php if(count($atasanList)): ?>

        <div class="section-title">
            Approval Hierarchy
        </div>

        <?php foreach($atasanList as $atasan): ?>

            <div class="manager-card">

                <div class="manager-name">
                    <?= htmlspecialchars($atasan['fullname']) ?>
                </div>

                <div class="manager-level">
                    <?= htmlspecialchars($atasan['level']) ?>
                </div>

                <div class="manager-email">
                    <?= htmlspecialchars($atasan['email']) ?>
                </div>

            </div>

        <?php endforeach; ?>

    <?php endif; ?>

</div>

<div class="footer-space"></div>

<?php include('bottom-nav.html'); ?>

</body>
</html>