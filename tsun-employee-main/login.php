<?php

session_start();
require 'db.php';

$error = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {

    $email = $_POST['email'];
    $password = $_POST['password'];

    $stmt = $conn->prepare(
        "SELECT * FROM tsundb.m_login WHERE email = ? AND password = ?"
    );

    $stmt->bind_param(
        "ss",
        $email,
        $password
    );

    $stmt->execute();

    $result = $stmt->get_result();

    if ($result->num_rows === 1) {

        $user = $result->fetch_assoc();
        $_SESSION['email'] = $user['email'];
        $_SESSION['fullname'] = $user['fullname'];
        //echo "LOGIN SUCCESS";
        header("Location: dashboard.php");
        exit;

    } else {

        $error = "Invalid email or password.";

    }
}

?>

<!DOCTYPE html>
<html lang="en">

<head>

<meta charset="UTF-8">
<meta name="viewport"
      content="width=device-width, initial-scale=1.0">

<title>Talisman Employee Portal</title>

<link href="https://fonts.googleapis.com/css2?family=Figtree:wght@300;400;500;600;700;800&display=swap"
      rel="stylesheet">

<link rel="stylesheet"
href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">

<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>

<style>

:root{
    --plum:#2F2131;
    --plum-rich:#2F2131;
    --gold:#2F2131;
}

*{
    box-sizing:border-box;
}

html,
body{
    margin:0;
    height:100%;
}

body{

    display:flex;
    justify-content:center;
    align-items:center;

    font-family: "Figtree", system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif;

    overflow:hidden;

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

body::before{

    content:"";

    position:absolute;

    width:340px;
    height:340px;

    top:-100px;
    left:-100px;

    border-radius:50%;

    background:
        rgba(47,33,49,.18);

    filter:blur(80px);
}

body::after{

    content:"";

    position:absolute;

    width:340px;
    height:340px;

    bottom:-100px;
    right:-100px;

    border-radius:50%;

    background:
        rgba(47, 33, 49, .18);

    filter:blur(80px);
}

.login-wrapper{

    position:relative;
    z-index:2;

    width:100%;
    max-width:430px;

    padding:20px;
}

.login-card{

    padding:34px;

    border-radius:32px;

    background:
      linear-gradient(
        145deg,
        rgba(255,255,255,.58),
        rgba(255,255,255,.18)
      );

    border:1px solid rgba(255,255,255,.90);

    backdrop-filter:blur(24px);
    -webkit-backdrop-filter:blur(24px);

    box-shadow:
      0 25px 50px rgba(47,33,49,.12),
      inset 0 1px 1px rgba(255,255,255,.90);
}

.logo{

    width:84px;
    height:84px;

    margin:0 auto 16px;

    border-radius:18px;

    display:flex;
    justify-content:center;
    align-items:center;

    overflow:hidden;
    background:#fff;
    border:2px solid rgba(47,33,49,.55);
    box-shadow:0 10px 24px rgba(47,33,49,.14);
}

.logo img{

    display:block;
    width:100%;
    height:100%;
    padding:6px;
    object-fit:contain;
}

.title{

    text-align:center;

    margin:0;

    font-size:3rem;

    font-family: "Figtree", system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif;

    color:var(--plum);
}

.subtitle{

    text-align:center;

    margin-top:8px;
    margin-bottom:28px;

    color:#726B74;
}

.form-group{
    margin-bottom:16px;
}

.input-wrap{
    position:relative;
}

.input-wrap i{

    position:absolute;

    left:16px;
    top:50%;

    transform:translateY(-50%);

    color:#999;
}

.input-wrap input{

    width:100%;

    height:52px;

    padding-left:48px;

    border-radius:16px;

    border:1px solid rgba(47,33,49,.10);

    background:
      rgba(255,255,255,.8);

    font-size:15px;

    outline:none;
}

.input-wrap input:focus{

    border-color:var(--gold);

    box-shadow:
      0 0 0 4px rgba(47, 33, 49, .12);
}

.btn-login{

    width:100%;

    height:54px;

    margin-top:10px;

    border:none;

    border-radius:18px;

    cursor:pointer;

    color:white;

    font-weight:700;

    font-size:15px;

    background:
      linear-gradient(
        145deg,
        rgba(47,33,49,.95),
        rgba(47,33,49,.82)
      );

    border:2px solid #FFFFFF;

    box-shadow:
      0 12px 24px rgba(47,33,49,.16);
}

.btn-login:hover{
    opacity:.96;
}

.footer{

    margin-top:20px;

    text-align:center;

    color:#8a848e;

    font-size:12px;
}

.swal2-popup{
    border-radius:24px !important;
}

.swal2-confirm{
    background:#2F2131 !important;
}

</style>

</head>

<body>

<div class="login-wrapper">

    <div class="login-card">

        <div class="logo">
            <img
            src="https://talisman.co.id/assets/img/logo-mark.png"
            alt="Talisman">
        </div>

        <h1 class="title">
            Talisman
        </h1>

        <div class="subtitle">
            Employee Mobile Portal
        </div>

        <form method="POST">

            <div class="form-group">

                <div class="input-wrap">

                    <i class="fas fa-envelope"></i>

                    <input
                        type="email"
                        name="email"
                        placeholder="Email"
                        required>

                </div>

            </div>

            <div class="form-group">

                <div class="input-wrap">

                    <i class="fas fa-lock"></i>

                    <input
                        type="password"
                        name="password"
                        placeholder="Password"
                        required>

                </div>

            </div>

            <button
                type="submit"
                class="btn-login">

                <i class="fas fa-right-to-bracket"></i>
                Login

            </button>

        </form>

        <div class="footer">
            PT. Talisman Insurance Brokers
        </div>

    </div>

</div>

<?php if($error): ?>

<script>

Swal.fire({
    icon:'error',
    title:'Login Failed',
    text:'<?= $error ?>',
    confirmButtonColor:'#2F2131'
});

</script>

<?php endif; ?>

</body>
</html>