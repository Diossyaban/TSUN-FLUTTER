<?php
if (session_status() === PHP_SESSION_NONE) {
  session_start();
}

if (!isset($_SESSION['email']) || !isset($_SESSION['fullname'])) {
  header("Location: login.html");
  exit;
}

$fullname = $_SESSION['fullname'];
$email = $_SESSION['email'];
?>

<!-- Wrapper header -->
<div id="headerBar" style="padding: 0.5rem 1rem; display: flex; align-items: center; background: #014cbd; color: white;">
  <img src="https://cdn-icons-png.flaticon.com/512/2922/2922510.png"
       alt="Profile"
       style="width: 32px; height: 32px; border-radius: 50%; margin-right: 0.75rem; object-fit: cover; border: 1px solid white;">
  <div style="line-height: 1;">
    <div style="font-weight: bold; font-size: 0.75rem;"><?= htmlspecialchars($fullname) ?></div>
  </div>
  <div style="margin-left: auto;">
    <a href="logout.php"
       style="color: #0097b2; background: white; padding: 0.3rem 0.6rem; border-radius: 0.5rem; text-decoration: none; font-size: 0.75rem; font-weight: bold;">
      Logout
    </a>
  </div>
</div>

<!-- Notifikasi Koneksi -->
<div id="offlineAlert" style="display: none; background: #ff4d4d; color: white; text-align: center; padding: 0.5rem; font-size: 0.8rem;">
  🔌 Tidak ada koneksi internet. Periksa jaringan Anda.
</div>

<!-- Script Deteksi Koneksi -->
<script>
  function updateOnlineStatus() {
    const alert = document.getElementById("offlineAlert");
    if (navigator.onLine) {
      alert.style.display = "none";
    } else {
      alert.style.display = "block";
    }
  }

  window.addEventListener('load', updateOnlineStatus);
  window.addEventListener('online', updateOnlineStatus);
  window.addEventListener('offline', updateOnlineStatus);
</script>
