<?php
session_start();

if (!isset($_SESSION['email'])) {
    header("Location: index.html");
    exit;
}

$active = 'location';
?>
<!DOCTYPE html>
<html lang="en">

<head>

<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Talisman - My Location</title>

<link href="https://fonts.googleapis.com/css2?family=Figtree:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">

<link rel="stylesheet"
href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.2/css/all.min.css">

<link rel="stylesheet"
href="https://unpkg.com/leaflet@1.9.4/dist/leaflet.css"/>

<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>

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

html,
body{
    height:100%;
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
      linear-gradient(165deg,#FFFFFF 0%,#FFFFFF 55%,#FFFFFF 100%);
}

.page-header{
    display:flex;
    justify-content:space-between;
    align-items:center;
    margin-bottom:20px;
}

.header-left h1{
    margin:0;
    font-size:2rem;
    font-weight:800;
    color:var(--plum);
}

.header-left p{
    margin:6px 0 0;
    color:#726B74;
    font-size:.95rem;
}

.header-icon{
    width:58px;
    height:58px;

    border-radius:18px;

    display:flex;
    align-items:center;
    justify-content:center;

    background:
        linear-gradient(
            145deg,
            rgba(47,33,49,.92),
            rgba(47,33,49,.82)
        );

    border:2px solid #FFFFFF;

    color:#FFFFFF;

    box-shadow:
        0 10px 25px rgba(47,33,49,.20);

    font-size:22px;
}

.map-card{
    position:relative;
    overflow:hidden;

    border-radius:28px;

    background:
       linear-gradient(
         145deg,
         rgba(255,255,255,.55),
         rgba(255,255,255,.18)
       );

    border:1px solid rgba(255,255,255,.90);

    box-shadow:
        0 20px 40px rgba(47,33,49,.10),
        inset 0 1px 1px rgba(255,255,255,.95);

    backdrop-filter:blur(20px);
    -webkit-backdrop-filter:blur(20px);
}

#myMap{
    height:72vh;
    width:100%;
}

#loading{
    position:absolute;
    inset:0;

    display:flex;
    flex-direction:column;
    justify-content:center;
    align-items:center;

    background:rgba(255,255,255,.75);
    backdrop-filter:blur(8px);

    z-index:9999;
}

.spinner{
    width:46px;
    height:46px;

    border:4px solid rgba(0,0,0,.10);
    border-top:4px solid var(--gold);

    border-radius:50%;

    animation:spin .8s linear infinite;
}

@keyframes spin{
    to{
        transform:rotate(360deg);
    }
}

.loading-text{
    margin-top:14px;
    font-weight:600;
    color:var(--plum);
}

.location-info{
    padding:18px 20px;
    border-top:1px solid rgba(47,33,49,.08);
    background:rgba(255,255,255,.35);
}

.location-label{
    font-size:12px;
    color:#777;
}

.location-value{
    margin-top:5px;
    font-weight:600;
}

.leaflet-control-attribution{
    font-size:10px !important;
}

.custom-popup{
    text-align:center;
}

.custom-popup b{
    color:var(--plum);
}

</style>

</head>

<body>

<div class="page-header">

    <div class="header-left">
        <h1>My Location</h1>
        <p>Current GPS Position</p>
    </div>

    <div class="header-icon">
        <i class="fas fa-location-dot"></i>
    </div>

</div>

<div class="map-card">

    <div id="loading">
        <div class="spinner"></div>
        <div class="loading-text">
            Loading location...
        </div>
    </div>

    <div id="myMap"></div>

    <div class="location-info">

        <div class="location-label">
            GPS Coordinates
        </div>

        <div id="coords" class="location-value">
            Retrieving location...
        </div>

    </div>

</div>

<?php include('bottom-nav.html'); ?>

<script src="https://unpkg.com/leaflet@1.9.4/dist/leaflet.js"></script>

<script>

let map;

navigator.geolocation.getCurrentPosition(

    function(position){

        const lat = position.coords.latitude;
        const lng = position.coords.longitude;

        document.getElementById('coords').innerHTML =
            lat.toFixed(6) + ", " + lng.toFixed(6);

        map = L.map('myMap').setView([lat,lng],17);

        L.tileLayer(
            'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
            {
                maxZoom:19,
                attribution:'© OpenStreetMap'
            }
        ).addTo(map);

        const marker =
            L.marker([lat,lng]).addTo(map);

        marker.bindPopup(
            `
            <div class="custom-popup">
                <b>You Are Here</b>
                <br>
                ${lat.toFixed(6)},
                ${lng.toFixed(6)}
            </div>
            `
        ).openPopup();

        document
            .getElementById('loading')
            .style.display='none';
    },

    function(error){

        document
            .getElementById('loading')
            .style.display='none';

        Swal.fire({
            icon:'error',
            title:'Location Failed',
            text:'Please enable GPS and allow location access.'
        });
    },

    {
        enableHighAccuracy:true,
        timeout:15000,
        maximumAge:0
    }
);

</script>

</body>
</html>