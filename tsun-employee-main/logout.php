<?php

session_start();

if (!isset($_SESSION['email'])) {
    header("Location: login.php");
    exit;
}

?>

<!DOCTYPE html>
<html lang="en">

<head>

<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Logout</title>

<link href="https://fonts.googleapis.com/css2?family=Figtree:wght@300;400;500;600;700;800&display=swap"
      rel="stylesheet">

<link rel="stylesheet"
href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">

<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>

<style>

:root{
    --plum:#2F2131;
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
    align-items:center;
    justify-content:center;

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

.center-card{

    width:100%;
    max-width:420px;

    margin:20px;

    padding:36px;

    text-align:center;

    border-radius:32px;

    background:
      linear-gradient(
         145deg,
         rgba(255,255,255,.58),
         rgba(255,255,255,.18)
      );

    border:1px solid rgba(255,255,255,.9);

    backdrop-filter:blur(24px);
    -webkit-backdrop-filter:blur(24px);

    box-shadow:
      0 25px 50px rgba(47,33,49,.12),
      inset 0 1px 1px rgba(255,255,255,.9);
}

.logout-icon{

    width:90px;
    height:90px;

    margin:0 auto 24px;

    border-radius:50%;

    display:flex;
    justify-content:center;
    align-items:center;

    font-size:34px;

    color:#FFFFFF;

    background:
      linear-gradient(
         145deg,
         rgba(47,33,49,.95),
         rgba(47,33,49,.82)
      );

    border:3px solid #FFFFFF;
}

h1{

    margin:0;

    color:var(--plum);

    font-size:2.6rem;

    font-family: "Figtree", system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif;
}

.subtitle{

    margin-top:10px;

    color:#726B74;

    line-height:1.6;
}

.loader{

    width:40px;
    height:40px;

    margin:30px auto 0;

    border:4px solid rgba(47,33,49,.15);
    border-top:4px solid var(--gold);

    border-radius:50%;

    animation:spin 1s linear infinite;
}

@keyframes spin{
    to{
        transform:rotate(360deg);
    }
}

.swal2-popup{
    border-radius:28px !important;

    backdrop-filter:blur(20px);

    background:
        rgba(255,255,255,.92) !important;
}

.swal2-confirm{

    background:
      linear-gradient(
         145deg,
         rgba(47,33,49,.95),
         rgba(47,33,49,.82)
      ) !important;

    border:2px solid #2F2131 !important;
}

.swal2-cancel{
    background:#c5c5c5 !important;
}

</style>

</head>

<body>

<div class="center-card">

    <div class="logout-icon">
        <i class="fas fa-right-from-bracket"></i>
    </div>

    <h1>Logout</h1>

    <div class="subtitle">
        Preparing secure sign out...
    </div>

    <div class="loader"></div>

</div>

<script>

setTimeout(function(){

    Swal.fire({

        title:'Sign Out',

        text:'Are you sure you want to logout from Talisman Employee Portal?',

        icon:'question',

        showCancelButton:true,

        confirmButtonText:'Logout',

        cancelButtonText:'Stay Logged In',

        reverseButtons:true

    }).then((result)=>{

        if(result.isConfirmed){

            window.location.href='do_logout.php';

        }else{

            window.location.href='dashboard.php';

        }

    });

},500);

</script>

</body>
</html>