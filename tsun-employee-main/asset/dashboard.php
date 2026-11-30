<?php
session_start();
if (!isset($_SESSION['email']) || !isset($_SESSION['fullname'])) {
  header("Location: index.html");
  exit;

$fullname = $_SESSION['fullname'];
$email = $_SESSION['email'];
}

?>

<?php
require 'db.php';
include('header.php');
include('bottom-nav.html');

$spends = $conn->query("SELECT estimated_premium, class_of_business, client_prospect_name, created_at FROM m_activity ORDER BY created_at DESC LIMIT 2");
$menus = [
  ["name" => "e-Marketing", "icon" => "<i class='fa-solid fa-chart-bar'></i>", "color" => "#1976d2", "link" => "menu_marketing.php"],
  ["name" => "e-Human Capital", "icon" => "<i class='fa fa-calendar-check'></i>", "color" => "#388e3c", "link" => "absen_history.php"],
  ["name" => " e-Placement & Servicing", "icon" => "<i class='fa fa-money-bill-wave'></i>", "color" => "#2F2131", "link" => "reimbursement.php"],
  ["name" => "e-General Affairs", "icon" => "<i class='fa fa-history'></i>", "color" => "#0097b2", "link" => "absen_history.php"],
  ["name" => "e-Risk Management", "icon" => "<i class='fa fa-user-circle'></i>", "color" => "#7b1fa2", "link" => "profile.php"],
  ["name" => "e-Internal Audit", "icon" => "<i class='fa fa-qrcode'></i>", "color" => "#2F2131", "link" => "camera_qr.php"],
 
];
?>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>Dashboard</title>
  <link href="https://fonts.googleapis.com/css2?family=Figtree:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
  <style>
    * {
  box-sizing: border-box;
}
body {
  margin: 0;
  font-family: "Figtree", system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif;
  background: #FFFFFF;
  color: #333;
}
.container {
  padding: 1rem;
}
.card {
  background: #2962ff;
  border-radius: 1rem;
  color: white;
  padding: 1.5rem;
  margin-bottom: 1rem;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.2);
}
.card h2 {
  margin: 0 0 0.5rem;
  font-size: 2rem;
}
.card .target {
  font-size: 0.9rem;
  margin-top: 0.5rem;
  color: rgba(255, 255, 255, 0.8);
}
.spends, .wishlist {
  background: white;
  border-radius: 1rem;
  padding: 1rem;
  margin-bottom: 1.5rem;
  box-shadow: 0 4px 12px rgba(0, 0, 0, 0.05);
}
.spends h3, .wishlist h3 {
  margin-top: 0;
  margin-bottom: 1rem;
  font-size: 1.1rem;
  color: #333;
}
.spends-item, .wishlist-item {
  display: flex;
  align-items: center;
  margin-bottom: 1rem;
}
.spends-item:last-child, .wishlist-item:last-child {
  margin-bottom: 0;
}
.icon {
  width: 40px;
  height: 40px;
  border-radius: 50%;
  background: #ccc;
  display: flex;
  justify-content: center;
  align-items: center;
  color: white;
  margin-right: 1rem;
  font-weight: bold;
  font-size: 1rem;
}
.wishlist-item {
  flex-direction: column;
  text-align: center;
  width: 60px;
}
.wishlist-item .icon {
  margin-bottom: 0.5rem;
}
.bottom-nav {
    position: fixed;
    bottom: 0;
    left: 0;
    width: 100%;
    background: white;
    display: flex;
    justify-content: space-around;
    align-items: center;
    padding: 0.5rem 0;
    box-shadow: 0 -2px 6px rgba(0, 0, 0, 0.1);
    border-top-left-radius: 1rem;
    border-top-right-radius: 1rem;
    z-index: 999;
  }

  .bottom-nav div {
    text-align: center;
    font-size: 0.75rem;
    color: #333;
  }

  .bottom-nav div .icon {
    font-size: 1.6rem;
    margin-bottom: 0.2rem;
  }

  .center-btn {
    background: #0097b2;
    color: white;
    width: 60px;
    height: 60px;
    border-radius: 50%;
    display: flex;
    justify-content: center;
    align-items: center;
    font-size: 1.5rem;
    box-shadow: 0 4px 12px rgba(0, 0, 0, 0.2);
    margin-top: -30px;
    cursor: pointer;
  }

  .bottom-nav div:hover {
    color: #ff2929ed;
  }
 .banner-carousel {
  overflow-x: auto;
  scroll-snap-type: x mandatory;
  display: flex;
  -webkit-overflow-scrolling: touch;
  border-radius: 0.5rem;
  margin-bottom: 1rem;
}

.carousel-track {
  display: flex;
  width: 300%;
}

.slide {
  flex: 0 0 100%;
  scroll-snap-align: center;
  position: relative;
}

.slide img {
  width: 100%;
  height: auto;
  object-fit: cover;
  border-radius: 0.5rem;
  display: block;
}
.global-network-section {
    text-align: center;
    padding: 2rem 1rem;
    background-color: #FFFFFF;
    border-radius: 1rem;
    max-width: 800px;
    margin: 0 auto;
  }

  .global-network-section h3 {
    font-size: 1.25rem;
    margin-bottom: 1.5rem;
    color: #333;
    font-weight: 600;
  }

  .logo-grid {
    display: flex;
    flex-wrap: wrap;
    justify-content: center;
    gap: 1.5rem;
    margin-bottom: 1.5rem;
  }

  .logo-grid img {
    max-height: 50px;
    object-fit: contain;
  }

  .social-icons {
    display: flex;
    justify-content: center;
    gap: 1.5rem;
  }

  .social-icons a {
    font-size: 1.8rem;
    color: #0077b5;
    transition: transform 0.2s ease;
  }

  .social-icons a.facebook {
    color: #1877f2;
  }

  .social-icons a.web {
    color: #555;
  }

  .social-icons a:hover {
    transform: scale(1.2);
  }
grid-template-columns: repeat(auto-fit, minmax(60px, 1fr));
  </style>
</head>
<body>
    
  <div class="container">
    <div class="banner-carousel">
  <div class="carousel-track" id="carouselTrack">
    <div class="slide">
      <img src="https://app1.talisman.host/gambar1.jpeg" alt="Banner 1">
    </div>
    <div class="slide">
      <img src="https://app1.talisman.host/gambar2.jpeg" alt="Banner 2">
    </div>
    <div class="slide">
      <img src="https://app1.talisman.host/gambar3.jpeg" alt="Banner 3">
    </div>
  </div>
</div>
<div class="wishlist">
  <h3 style="margin-bottom: 1rem;">Menu</h3>
  <div style="display: grid; grid-template-columns: repeat(3, 1fr); gap: 1rem;">
    <?php foreach ($menus as $menu): ?>
      <div onclick="window.location='<?php echo $menu['link']; ?>'" 
           style="display: flex; flex-direction: column; align-items: center; text-align: center; cursor: pointer;">
        <div class="icon" 
             style="background: <?php echo $menu['color']; ?>; color: white; width: 50px; height: 50px; display: flex; align-items: center; justify-content: center; border-radius: 50%; font-size: 1.4rem;">
          <?php echo $menu['icon']; ?>
        </div>
        <span style="font-size: 0.8rem; margin-top: 0.4rem;"><?php echo $menu['name']; ?></span>
      </div>
    <?php endforeach; ?>
  </div>
</div>

 <div class="global-network-section">
  <h3>Our Global Networks:</h3>

  <div class="logo-grid">
    <img src="https://app1.talisman.host/asset/Euribron-Logo.png" alt="Euribron" />
    <img src="https://app1.talisman.host/asset/GBN logo.jpg" alt="GBN" />
    <img src="https://app1.talisman.host/asset/WBN-logo.png" alt="WBN" />
    <img src="https://app1.talisman.host/asset/aesis-logo.png" alt="Aesis" />
    <img src="https://app1.talisman.host/asset/UNIBA-Partners.jpg" alt="UNIBA" />
    <img src="https://app1.talisman.host/asset/trc.png" alt="TrustRC" />
  </div>

  <div class="social-icons">
    <a href="https://www.linkedin.com" target="_blank"><i class="fab fa-linkedin"></i></a>
    <a href="https://www.facebook.com" target="_blank" class="facebook"><i class="fab fa-facebook"></i></a>
    <a href="https://app1.talisman.host" target="_blank" class="web"><i class="fas fa-globe"></i></a>
  </div>
</div>

   

 

</body>
</html>
