<?php
  
  session_start();
  if (!isset($_SESSION['email']) || !isset($_SESSION['fullname'])) {
    header("Location: login.html");
    exit;
  }

  $fullname = $_SESSION['fullname'];
  $email = $_SESSION['email'];

  include('header.php');
  include('bottom-nav.html');
?>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>Dashboard Modern</title>
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
  <link href="https://fonts.googleapis.com/css2?family=Figtree:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
  <script src="https://cdn.jsdelivr.net/npm/chart.js"></script>
  <style>
    body {
      font-family: "Figtree", system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif;
      background: #FFFFFF;
      margin: 0;
      padding-bottom: 80px;
    }
    .container {
      padding: 1rem;
    }
    .menu-tabs {
      display: flex;
      overflow-x: auto;
      gap: 1rem;
      padding: 1rem 0;
    }
    .menu-tab {
      flex: 0 0 auto;
      text-align: center;
      padding: 0.5rem;
      background: white;
      border-radius: 10px;
      box-shadow: 0 2px 6px rgba(0,0,0,0.05);
      min-width: 80px;
    }
    .menu-tab i {
      font-size: 1.5rem;
      display: block;
      margin-bottom: 5px;
    }
    .overview {
      margin-top: 2rem;
      background: white;
      border-radius: 12px;
      padding: 1rem;
      box-shadow: 0 2px 6px rgba(0,0,0,0.05);
    }
    .overview h3 {
      margin-bottom: 1rem;
    }
    .stats-boxes {
      display: flex;
      justify-content: space-between;
      margin-top: 1rem;
      gap: 1rem;
    }
    .stat {
      background: #FFFFFF;
      padding: 1rem;
      border-radius: 10px;
      flex: 1;
      text-align: center;
      font-size: 0.9rem;
    }
    .stat h4 {
      margin: 0;
      font-size: 1.2rem;
      color: #333;
    }
    .orders {
      margin-top: 2rem;
    }
    .order-item {
      background: white;
      border-radius: 10px;
      padding: 1rem;
      margin-bottom: 1rem;
      box-shadow: 0 2px 6px rgba(0,0,0,0.05);
      display: flex;
      justify-content: space-between;
      align-items: center;
    }
    .order-item img {
      width: 40px;
      height: 40px;
      border-radius: 50%;
    }
  </style>
</head>
<body>
  <div class="container">
    <div class="menu-tabs">
      <div class="menu-tab"><i class="fas fa-chart-line"></i><span>Analytics</span></div>
      <div class="menu-tab"><i class="fas fa-users"></i><span>Customers</span></div>
      <div class="menu-tab"><i class="fas fa-box"></i><span>Orders</span></div>
      <div class="menu-tab"><i class="fas fa-tasks"></i><span>Tasks</span></div>
      <div class="menu-tab"><i class="fas fa-cog"></i><span>Settings</span></div>
    </div>

    <div class="overview">
      <h3>Overview</h3>
      <canvas id="revenueChart" height="100"></canvas>
      <div class="stats-boxes">
        <div class="stat">
          <small>Total Revenue</small>
          <h4>$32,575</h4>
        </div>
        <div class="stat">
          <small>Total Profit</small>
          <h4>$20,590</h4>
        </div>
        <div class="stat">
          <small>Total Visits</small>
          <h4>17,430</h4>
        </div>
      </div>
    </div>

    <div class="orders">
      <h3>Recent Orders</h3>
      <div class="order-item">
        <div>
          <strong>Daniel Wellington Classic</strong><br>
          <small>Stripe • Aug 11</small>
        </div>
        <span style="font-weight: 600; color: #0763fe;">$149.21</span>
      </div>
      <div class="order-item">
        <div>
          <strong>Apple AirPods</strong><br>
          <small>Paypal • Aug 10</small>
        </div>
        <span style="font-weight: 600; color: #0763fe;">$249.99</span>
      </div>
    </div>
  </div>

  <script>
    const ctx = document.getElementById('revenueChart');
    new Chart(ctx, {
      type: 'line',
      data: {
        labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'],
        datasets: [{
          label: 'Revenue',
          data: [33000, 30500, 31000, 32500, 29500, 27800, 33000],
          fill: true,
          borderColor: '#4A90E2',
          tension: 0.4,
          backgroundColor: 'rgba(74, 144, 226, 0.1)'
        }]
      },
      options: {
        plugins: { legend: { display: false } },
        scales: {
          y: { ticks: { color: '#555' } },
          x: { ticks: { color: '#555' } }
        }
      }
    });
  </script>
</body>
</html>