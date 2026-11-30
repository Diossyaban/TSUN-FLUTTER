<?php
session_start();
if (!isset($_SESSION['email']) || !isset($_SESSION['fullname'])) {
  header("Location: index.html");
  exit;
}
$fullname = $_SESSION['fullname'];
$email = $_SESSION['email'];

// Sertakan header jika ada
// include 'header.php';

// Sertakan bottom navigation

?>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <title>Absen Lokasi</title>
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <link href="https://fonts.googleapis.com/css2?family=Figtree:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
  <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
  <style>
    body {
      font-family: "Figtree", system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif;
      margin: 0;
      background: #FFFFFF;
      padding-bottom: 80px; /* ruang untuk bottom-nav */
    }
    .container {
      max-width: 500px;
      margin: 1rem auto;
      background: #fff;
      padding: 1rem;
      border-radius: 1rem;
      box-shadow: 0 4px 10px rgba(0,0,0,0.1);
    }
    h3 {
      margin-top: 0;
      color: #0d47a1;
    }
    video, canvas {
      width: 100%;
      border-radius: 1rem;
      background: #000;
    }
    .form-group {
      margin-top: 1rem;
      text-align: left;
    }
    .form-group label {
      display: block;
      margin-bottom: 0.3rem;
      font-weight: 600;
    }
    .form-group input,
    .form-group textarea {
      width: 100%;
      padding: 0.6rem 1rem;
      border: 1px solid #ccc;
      border-radius: 0.6rem;
      font-size: 0.9rem;
      box-sizing: border-box;
    }
    .btn-absen {
      width: 100%;
      padding: 0.75rem;
      margin-top: 1.5rem;
      background: #0d47a1;
      color: #fff;
      border: none;
      border-radius: 0.6rem;
      font-size: 1rem;
      font-weight: 600;
      cursor: pointer;
    }
    .btn-absen[disabled] {
      background: #999;
      cursor: not-allowed;
    }
  </style>
</head>
<body>

  <div class="container">
    <h3>Absen Lokasi</h3>

    <!-- Video preview -->
    <video id="camera" autoplay playsinline></video>
    <canvas id="preview" style="display:none;"></canvas>

    <!-- Waktu absen auto WIB -->
    <div class="form-group">
      <label for="absen-time">Jam Absen (WIB)</label>
      <input type="time" id="absen-time" required />
    </div>

    <!-- Keterangan optional -->
    <div class="form-group">
      <label for="keterangan">Keterangan (opsional)</label>
      <textarea id="keterangan" rows="3" placeholder="Contoh: Datang tepat waktu"></textarea>
    </div>

    <!-- Tombol absen -->
    <button id="btnAbsen" class="btn-absen" disabled>Absen Sekarang</button>
  </div>

  <script>
    const video     = document.getElementById('camera');
    const canvas    = document.getElementById('preview');
    const btn       = document.getElementById('btnAbsen');
    const kantorLat = -6.227920089300436;
    const kantorLng = 106.80623240543774;
    const maxDist   = 100; // meter
    let lat, lng;

    // Inisialisasi kamera depan
    navigator.mediaDevices.getUserMedia({ video: { facingMode: 'user' } })
      .then(stream => video.srcObject = stream)
      .catch(() => Swal.fire('Gagal','Tidak bisa mengakses kamera','error'));

    // Ambil geolokasi dan cek radius
    navigator.geolocation.getCurrentPosition(pos => {
      lat = pos.coords.latitude;
      lng = pos.coords.longitude;
      const dist = getDistance(lat, lng, kantorLat, kantorLng) * 1000;
      if (dist <= maxDist) {
        btn.disabled = false;
      } else {
        Swal.fire('Gagal', `Anda ${Math.round(dist)} m dari kantor (maks ${maxDist} m)`, 'error');
      }
    }, () => {
      Swal.fire('Gagal','Tidak bisa mengambil lokasi','error');
    });

    // Set default jam WIB
    window.addEventListener('DOMContentLoaded', () => {
      const now = new Date();
      const utc = now.getTime() + (now.getTimezoneOffset() * 60000);
      const wib = new Date(utc + 7*3600000);
      const hh = String(wib.getHours()).padStart(2,'0');
      const mm = String(wib.getMinutes()).padStart(2,'0');
      document.getElementById('absen-time').value = `${hh}:${mm}`;
    });

    // Hitung jarak haversine
    function getDistance(lat1, lon1, lat2, lon2) {
      const R = 6371;
      const dLat = deg2rad(lat2 - lat1);
      const dLon = deg2rad(lon2 - lon1);
      const a = Math.sin(dLat/2)**2 + Math.cos(deg2rad(lat1))*
                Math.cos(deg2rad(lat2))*Math.sin(dLon/2)**2;
      const c = 2 * Math.atan2(Math.sqrt(a), Math.sqrt(1-a));
      return R * c;
    }
    function deg2rad(deg){ return deg * (Math.PI/180); }

    // Fungsi absen
    btn.addEventListener('click', async () => {
      const waktu = document.getElementById('absen-time').value;
      if (!waktu) {
        Swal.fire('Gagal','Silakan isi jam absen','error');
        return;
      }

      // Tangkap gambar
      const ctx = canvas.getContext('2d');
      canvas.width  = video.videoWidth;
      canvas.height = video.videoHeight;
      ctx.drawImage(video, 0, 0);
      const foto = canvas.toDataURL('image/jpeg');

      // Kirim ke server
      const form = new FormData();
      form.append('email', '<?= $email ?>');
      form.append('lat', lat);
      form.append('lng', lng);
      form.append('waktu', waktu);
      form.append('keterangan', document.getElementById('keterangan').value);
      form.append('foto', foto);

      try {
        const res = await fetch('submit_absen_marketing.php', { method: 'POST', body: form });
        const data = await res.json();
        if (data.success) {
          Swal.fire('Sukses', data.message, 'success')
            .then(() => window.location.href = 'menu_marketing.php');
        } else {
          Swal.fire('Gagal', data.message, 'error');
        }
      } catch (err) {
        Swal.fire('Error', err.message, 'error');
      }
    });
  </script>
</body>
</html>
