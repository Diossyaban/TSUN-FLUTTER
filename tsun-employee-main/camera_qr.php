<?php

session_start();

if (!isset($_SESSION['email'])) {

    header("Location: login.php");
    exit;

}

$active = '';

?>

<!DOCTYPE html>
<html lang="en">

<head>

<meta charset="UTF-8">
<meta name="viewport"
      content="width=device-width, initial-scale=1.0">

<title>QR Scanner</title>

<script src="https://unpkg.com/html5-qrcode"></script>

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

    margin-bottom:22px;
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

    font-size:24px;

    color:#FFFFFF;

    border:2px solid #FFFFFF;

    background:
      linear-gradient(
         145deg,
         rgba(47,33,49,.92),
         rgba(47,33,49,.82)
      );
}

.glass-card{

    border-radius:32px;

    overflow:hidden;

    padding:24px;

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

#reader{

    border-radius:24px;
    overflow:hidden;
}

#reader video{
    border-radius:24px;
}

.scan-frame{

    padding:10px;

    border-radius:24px;

    background:
      rgba(255,255,255,.35);
}

.result-card{

    margin-top:18px;

    padding:18px;

    border-radius:18px;

    background:
      rgba(255,255,255,.45);

    border:1px solid rgba(255,255,255,.80);
}

.result-label{

    font-size:12px;
    color:#777;
}

.result-text{

    margin-top:8px;

    color:var(--plum);

    word-break:break-word;

    font-weight:600;
}

.action-row{

    display:flex;
    gap:12px;

    margin-top:20px;
}

.btn{

    flex:1;

    height:52px;

    border:none;

    border-radius:18px;

    cursor:pointer;

    font-weight:700;

    font-size:14px;
}

.btn-back{

    color:white;

    background:
      linear-gradient(
         145deg,
         rgba(47,33,49,.92),
         rgba(47,33,49,.82)
      );

    border:2px solid #FFFFFF;
}

.btn-refresh{

    color:var(--plum);

    background:
      rgba(255,255,255,.55);

    border:1px solid rgba(255,255,255,.90);
}

#reader__scan_region{

    background:transparent !important;
}

#reader__dashboard{
    display:none !important;
}

</style>

</head>

<body>

<div class="page-header">

    <div>

        <h1 class="page-title">
            QR Scanner
        </h1>

        <div class="page-subtitle">
            Scan Attendance QR Code
        </div>

    </div>

    <div class="header-icon">
        <i class="fas fa-qrcode"></i>
    </div>

</div>

<div class="glass-card">

    <div class="scan-frame">

        <div id="reader"></div>

    </div>

    <div class="result-card">

        <div class="result-label">
            SCAN RESULT
        </div>

        <div
            id="result"
            class="result-text">

            Waiting for QR code...

        </div>

    </div>

    <div class="action-row">

        <button
            class="btn btn-refresh"
            onclick="location.reload()">

            <i class="fas fa-rotate"></i>
            Rescan

        </button>

        <button
            class="btn btn-back"
            onclick="window.location='dashboard.php'">

            <i class="fas fa-arrow-left"></i>
            Back

        </button>

    </div>

</div>

<script>

function onScanSuccess(decodedText){

    document.getElementById('result')
        .innerHTML = decodedText;

    html5QrCode.stop();

    /*
    Example:

    window.location =
    "verify_qr.php?q=" +
    encodeURIComponent(decodedText);

    */
}

function onScanFailure(error){
}

const html5QrCode =
    new Html5Qrcode("reader");

Html5Qrcode.getCameras()
.then(devices => {

    if (!devices.length) return;

    let backCam =
        devices.find(device =>
            device.label
            .toLowerCase()
            .includes('back')
        ) ||
        devices.find(device =>
            device.label
            .toLowerCase()
            .includes('rear')
        );

    let cameraId =
        backCam
        ? backCam.id
        : devices[0].id;

    html5QrCode.start(
        cameraId,
        {
            fps:10,
            qrbox:250
        },
        onScanSuccess,
        onScanFailure
    );

})
.catch(err => {

    document
        .getElementById('result')
        .innerHTML =
        'Camera access failed';

});

</script>

</body>
</html>