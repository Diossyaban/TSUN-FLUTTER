<?php
  $active = 'absen'; // ⬅️ Ini untuk tandai "Home" aktif
  // Bisa juga sekalian session check di sini
  // session_start(); if(!isset($_SESSION['login'])){ header("Location: login.php"); }
?>
<?php
session_start();
if (!isset($_SESSION['email'])) {
  header("Location: index.html");
  exit;
}
$fullname = $_SESSION['fullname'];
include('bottom-nav.html');
?>


<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Absen Lokasi</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
  <link rel="preconnect" href="https://fonts.googleapis.com">
<link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>

<link href="https://fonts.googleapis.com/css2?family=Figtree:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
  <style>
:root {
  --bg-base: #FFFFFF;
  --parchment: #FFFFFF;
  --plum: #2F2131;
  --plum-rich: #2F2131;
  --plum-deep: #2F2131;
  --gold: #2F2131;
  --gold-rich: #2F2131;
  --gold-soft: rgba(47, 33, 49, 0.08);

  --glass-light: rgba(255, 255, 255, 0.42);
  --specular-top: rgba(255, 255, 255, 0.88);
  --specular-plum: rgba(255, 255, 255, 0.52);
  --blur-ios: blur(10px) saturate(200%);
}

* {
  box-sizing: border-box;
  -webkit-tap-highlight-color: transparent;
}

html,
body {
  min-height: 100%;
  margin: 0;
  padding: 0;
  overflow-x: hidden;
  font-family: "Figtree", system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif;
  color: var(--plum);

  background-color: var(--bg-base);
  background-image:
    radial-gradient(circle at 86% 5%, rgba(47,33,49, 0.22), transparent 38%),
    radial-gradient(circle at 14% 16%, rgba(47, 33, 49, 0.14), transparent 36%),
    radial-gradient(circle at 18% 58%, rgba(47,33,49, 0.14), transparent 44%),
    radial-gradient(circle at 82% 88%, rgba(47,33,49, 0.24), transparent 42%),
    linear-gradient(165deg, #FFFFFF 0%, #FFFFFF 55%, #FFFFFF 100%);
  background-attachment: fixed;
}

body {
  padding: 20px 20px 120px;
}

body::before,
body::after {
  content: "";
  position: fixed;
  border-radius: 50%;
  pointer-events: none;
  z-index: 0;
  filter: blur(44px);
}

body::before {
  width: 260px;
  height: 260px;
  top: -40px;
  left: 15%;
  background: rgba(47,33,49, 0.26);
}

body::after {
  width: 300px;
  height: 300px;
  bottom: -50px;
  right: 12%;
  background: rgba(47,33,49, 0.28);
}

.container {
  position: relative;
  z-index: 1;

  max-width: 620px;
  margin: auto;

  padding: 24px;
  border-radius: 28px;

  background: linear-gradient(
      145deg,
      rgba(255,255,255,.52) 0%,
      rgba(255,255,255,.12) 100%
  );

  border: 1px solid rgba(255,255,255,.76);
  border-top-color: var(--specular-top);

  box-shadow:
      0 18px 40px -10px rgba(47,33,49, 0.11),
      inset 0 1px 2px var(--specular-top);

  backdrop-filter: var(--blur-ios);
  -webkit-backdrop-filter: var(--blur-ios);
}

h3 {
  margin-top: 0;
  margin-bottom: 20px;

  text-align: center;

  font-family: "Figtree", system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif;
  font-size: 2rem;
  font-weight: 700;

  color: var(--plum);
}

video,
canvas {
  width: 100%;
  border-radius: 20px;
  display: block;

  border: 1px solid rgba(47,33,49,.08);

  box-shadow:
      0 10px 25px rgba(47,33,49,.08);
}

#preview {
  display: none;
  margin-top: 15px;
}

textarea {
  width: 100%;
  min-height: 90px;
  margin-top: 18px;

  border-radius: 18px;
  border: 1px solid rgba(47,33,49,.10);

  padding: 14px;

  resize: none;

  background: rgba(255,255,255,.80);

  font-family: inherit;
  font-size: 14px;

  outline: none;
}

textarea:focus {
  border-color: var(--gold);
  box-shadow: 0 0 0 4px rgba(47,33,49,.12);
}

button {
  width: 100%;
  margin-top: 18px;
  padding: 15px 18px;

  border: none;
  border-radius: 20px;

  font-weight: 700;
  font-size: 15px;

  cursor: pointer;

  color: #FFFFFF;

  background: linear-gradient(
      145deg,
      rgba(47,33,49, 0.90) 0%,
      rgba(47,33,49, 0.82) 100%
  );

  border: 2px solid #FFFFFF;

  box-shadow:
      0 12px 26px rgba(47,33,49, 0.30),
      inset 0 1.5px 1.5px rgba(255,255,255,.45);

  transition: all .2s ease;
}

button:hover {
  transform: translateY(-2px);
}

button:active {
  transform: scale(.98);
}

@media (max-width: 480px) {
  .container {
    padding: 18px;
    border-radius: 24px;
  }

  h3 {
    font-size: 1.7rem;
  }
}
</style>
</head>
<body>

<div class="container">
  <h3>Absen Lokasi</h3>
  <video id="camera" autoplay playsinline></video>
  <canvas id="preview"></canvas>

  <textarea id="keterangan" placeholder="Keterangan singkat (opsional)"></textarea>

  <button onclick="ambilAbsen()">Absen Sekarang</button>
</div>

<script>
  const video = document.getElementById("camera");
  const canvas = document.getElementById("preview");
  let lat = null, lng = null;
-6.227319487044703, 106.80486447884789
  // Lokasi kantor referensi
  const kantorLat = -6.227920089300436;
  const kantorLng = 106.80623240543774;

  // Kamera depan (selfie)
  navigator.mediaDevices.getUserMedia({ video: { facingMode: "user" } })
    .then(stream => video.srcObject = stream)
    .catch(err => Swal.fire("Gagal", "Tidak bisa mengakses kamera", "error"));

  // Lokasi
  navigator.geolocation.getCurrentPosition(pos => {
    lat = pos.coords.latitude;
    lng = pos.coords.longitude;

    const dist = getDistanceFromLatLonInKm(kantorLat, kantorLng, lat, lng) * 1000;
    if (dist > 100) {
      Swal.fire("Gagal", `Jarak Anda ${Math.round(dist)} meter dari kantor (maks 100m)`, "error");
    }
  }, () => {
    Swal.fire("Gagal", "Tidak bisa mengambil lokasi", "error");
  });

  // Hitung jarak
  function getDistanceFromLatLonInKm(lat1, lon1, lat2, lon2) {
    const R = 6371;
    const dLat = deg2rad(lat2 - lat1);
    const dLon = deg2rad(lon2 - lon1);
    const a =
      Math.sin(dLat / 2) * Math.sin(dLat / 2) +
      Math.cos(deg2rad(lat1)) * Math.cos(deg2rad(lat2)) *
      Math.sin(dLon / 2) * Math.sin(dLon / 2);
    const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1 - a));
    return R * c;
  }

  function deg2rad(deg) {
    return deg * (Math.PI / 180);
  }

  // Absen
  async function ambilAbsen() {
    if (!lat || !lng) {
      Swal.fire("Gagal", "Lokasi belum tersedia", "error");
      return;
    }

    // Ambil gambar
    const context = canvas.getContext("2d");
    canvas.width = video.videoWidth;
    canvas.height = video.videoHeight;
    context.drawImage(video, 0, 0);
    const imageBase64 = canvas.toDataURL("image/jpeg");

    const formData = new FormData();
    formData.append("lat", lat);
    formData.append("lng", lng);
    formData.append("foto", imageBase64);
    formData.append("waktu", new Date().toISOString());
    formData.append("status", "Masuk");
    formData.append("device", navigator.userAgent);
    formData.append("keterangan", document.getElementById("keterangan").value);

    const res = await fetch("submit_absen.php", {
      method: "POST",
      body: formData
    });

    const hasil = await res.json();
    if (hasil.success) {
      Swal.fire("Sukses", hasil.message, "success").then(() => {
        window.location = "dashboard.php";
      });
    } else {
      Swal.fire("Gagal", hasil.message, "error");
    }
  }
</script>
</body>
</html>
