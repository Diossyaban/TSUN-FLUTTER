<?php
  $active = 'dashboard';
  session_start();
  if (!isset($_SESSION['email']) || !isset($_SESSION['fullname'])) {
    header("Location: login.html");
    exit;
  }

  $fullname = $_SESSION['fullname'];
  $email = $_SESSION['email'];

  require 'db.php';

  // Ambil data aktivitas (contoh)
  $spends = $conn->query("SELECT estimated_premium, class_of_business, client_prospect_name, created_at FROM m_activity ORDER BY created_at DESC LIMIT 2");

  // Ambil menu dari stored procedure
  $menus = [];
  $stmt = $conn->prepare("CALL sp_get_user_menus_by_email(?)");
  $stmt->bind_param("s", $email);
  if ($stmt->execute()) {
    $result = $stmt->get_result();
    while ($row = $result->fetch_assoc()) {
      $menus[] = $row;
    }
    $stmt->close();
    $conn->next_result();
  } else {
    // Fallback static jika SP gagal
    $menus = [
      ["menu_name" => "e-Marketing", "icon" => "", "link" => "menu_marketing.php"],
      ["menu_name" => "e-Human Capital", "icon" => "", "link" => "absen_history.php"],
      ["menu_name" => "e-Placement & Servicing", "icon" => "", "link" => "reimbursement.php"],
      ["menu_name" => "e-General Affairs", "icon" => "", "link" => "absen_history.php"],
      ["menu_name" => "e-Risk Management", "icon" => "", "link" => "profile.php"],
      ["menu_name" => "e-Internal Audit", "icon" => "", "link" => "camera_qr.php"],
    ];
  }

  /**
   * Maps Executive Menu items to local 3D PNG icons inside /asset/
   * (Excludes lifebuoy.png and falls back safely if a file is missing)
   */
  function getEditorialMenuIcon($menuLabel) {
    $label = strtolower(trim((string)$menuLabel));

    // Keyword-to-local /asset/ filename mapping
    $iconMap = [
      'marketing'   => 'combo-chart.png',
      'sales'       => 'briefcase.png',
      'client'    => 'goal.png',
      'human'       => 'conference-call.png',
      'hc'          => 'name-tag.png',
      'absen'       => 'calendar.png',
      'attendance'  => 'alarm-clock.png',
      'leave'       => 'airplane-take-off.png',
      'cuti'        => 'beach.png',
      'placement'   => 'handshake.png',
      'servicing'   => 'headset.png',
      'claim'       => 'security-checked.png',
      'mail'      => 'document.png',
      'reimburse'   => 'wallet.png',
      'finance'     => 'money-bag.png',
      'office'     => 'office.png',
      'ga'          => 'layers.png',
      'library'       => 'laptop.png',
      'risk'        => 'shield.png',
      'compliance'  => 'scales.png',
      'audit'       => 'search.png',
      'qr'          => 'qr-code.png',
      'scan'        => 'camera.png',
      'profile'     => 'user-male-circle.png',
      'report'      => 'pie-chart.png',
      'dashboard'          => 'server.png',
      'helpdesk'    => 'headset.png',
      'support'     => 'headset.png',
    ];

    $selectedFile = 'diamond.png';
    foreach ($iconMap as $keyword => $filename) {
      if (strpos($label, $keyword) !== false) {
        $selectedFile = $filename;
        break;
      }
    }

    // Verify file exists in local /asset/ directory
    if (is_file(__DIR__ . '/asset/' . $selectedFile)) {
      return '<img src="asset/' . rawurlencode($selectedFile) . '" alt="" loading="lazy" aria-hidden="true">';
    }

    // Fallback to diamond.png if available in /asset/
    if (is_file(__DIR__ . '/asset/diamond.png')) {
      return '<img src="asset/diamond.png" alt="" loading="lazy" aria-hidden="true">';
    }

    // Final crisp vector fallback
    return '<i class="fa-solid fa-gem" style="color: #2F2131; font-size: 1.5rem;" aria-hidden="true"></i>';
  }
?>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0, viewport-fit=cover"/>
  <title>Dashboard</title>
  <link rel="preconnect" href="https://fonts.googleapis.com">
  <link rel="preconnect" href="https://fonts.gstatic.com" crossorigin>
  <link href="https://fonts.googleapis.com/css2?family=Figtree:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
  <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.5.0/css/all.min.css">
  <style>
    :root {
      /* Warm Ivory Canvas + Deep #2F2131 Purple Brand Theme */
      --bg-base: #FFFFFF;
      --parchment: #FFFFFF;
      --plum: #2F2131;
      --plum-rich: #2F2131;
      --plum-deep: #2F2131;
      --gold: #2F2131;
      --gold-rich: #2F2131;
      --gold-soft: rgba(47, 33, 49, 0.08);

      /* Transparent iOS Liquid Glass Tokens */
      --glass-light: rgba(255, 255, 255, 0.42);
      --specular-top: rgba(255, 255, 255, 0.88);
      --specular-plum: rgba(255, 255, 255, 0.52);
      --blur-ios: blur(10px) saturate(200%);
    }

    * {
      box-sizing: border-box;
      -webkit-tap-highlight-color: transparent;
    }

    html, body {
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
      padding-bottom: 118px;
    }

    /* Ambient #2F2131 & Gold refracted orbs visible behind transparent glass */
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
      max-width: 680px;
      margin: 0 auto;
      padding: 0.95rem 1rem 1.5rem;
    }

    /* ==========================================================================
       1. TRANSPARENT #2F2131 PURPLE iOS LIQUID GLASS HEADER
       ========================================================================== */
    #headerBar,
    header,
    .header {
      position: sticky !important;
      top: 0 !important;
      z-index: 1002 !important;
      background: linear-gradient(
        180deg,
        rgba(47,33,49, 0.62) 0%,
        rgba(47,33,49, 0.44) 100%
      ) !important;
      color: var(--bg-base) !important;
      border-bottom: 1px solid rgba(255, 255, 255, 0.38) !important;
      box-shadow:
        0 12px 32px -6px rgba(47,33,49, 0.30),
        inset 0 1.5px 1px var(--specular-plum),
        inset 0 -1px 1px rgba(255, 255, 255, 0.30) !important;
      -webkit-backdrop-filter: var(--blur-ios) !important;
      backdrop-filter: var(--blur-ios) !important;
      overflow: hidden;
    }

    /* Curved liquid glass light refraction sheen */
    #headerBar::before,
    header::before {
      content: "";
      position: absolute;
      inset: 0;
      background: linear-gradient(
        110deg,
        rgba(255, 255, 255, 0.22) 0%,
        rgba(47,33,49, 0.12) 48%,
        rgba(255, 255, 255, 0.18) 100%
      );
      pointer-events: none;
    }

    #headerBar *,
    header *,
    .header * {
      color: #FFFFFF;
      text-shadow: 0 1px 3px rgba(47,33,49, 0.55);
    }

    #headerBar img,
    header img {
      border: 1.5px solid #FFFFFF !important;
      box-shadow: 0 4px 14px rgba(47,33,49, 0.30);
    }

    #headerBar a,
    header a {
      color: var(--plum) !important;
      text-shadow: none !important;
      background: rgba(255,255,255, 0.82) !important;
      border: 1px solid #FFFFFF !important;
      border-radius: 999px !important;
      font-weight: 700 !important;
      box-shadow: 0 4px 14px rgba(47,33,49, 0.22), inset 0 1px 0 #FFFFFF !important;
      -webkit-backdrop-filter: blur(14px);
      backdrop-filter: blur(14px);
    }

    #offlineAlert {
      background: rgba(47, 33, 49, 0.92) !important;
      color: #FFFFFF !important;
      font-weight: 700 !important;
      backdrop-filter: blur(16px);
      -webkit-backdrop-filter: blur(16px);
    }

    /* ==========================================================================
       2. EDITORIAL HEADINGS
       ========================================================================== */
    .section-heading {
      font-family: "Figtree", system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif;
      font-size: 1.52rem;
      font-weight: 700;
      letter-spacing: 0.01em;
      color: var(--plum);
      margin: 0 0 1rem 0;
      display: flex;
      align-items: center;
      justify-content: space-between;
    }

    .section-heading::after {
      content: "";
      flex: 1;
      height: 1px;
      margin-left: 14px;
      background: linear-gradient(90deg, rgba(47,33,49, 0.28), transparent);
    }

    /* ==========================================================================
       3. SINGLE BANNER (Transparent Liquid Glass Frame)
       ========================================================================== */
    .banner-wrapper {
      position: relative;
      margin-bottom: 1.4rem;
      border-radius: 1.4rem;
      padding: 6px;
      background: var(--glass-light);
      border: 1px solid rgba(255, 255, 255, 0.72);
      border-top-color: var(--specular-top);
      box-shadow: 0 16px 36px -10px rgba(47,33,49, 0.14), inset 0 1px 1px var(--specular-top);
      -webkit-backdrop-filter: var(--blur-ios);
      backdrop-filter: var(--blur-ios);
    }

    .banner-image {
      width: 100%;
      height: auto;
      display: block;
      object-fit: cover;
      border-radius: 1.05rem;
    }

    /* ==========================================================================
       4. EXECUTIVE MENU WITH LOCAL /ASSET/ 3D ICONS
       ========================================================================== */
    .wishlist {
      position: relative;
      background: linear-gradient(145deg, rgba(255, 255, 255, 0.52) 0%, rgba(255, 255, 255, 0.1) 10%);
      border: 1px solid rgba(255, 255, 255, 0.76);
      border-top-color: var(--specular-top);
      border-radius: 1.55rem;
      padding: 1.25rem 1.1rem;
      margin-bottom: 1.6rem;
      box-shadow: 0 18px 40px -10px rgba(47,33,49, 0.11), inset 0 1px 2px var(--specular-top);
      -webkit-backdrop-filter: var(--blur-ios);
      backdrop-filter: var(--blur-ios);
      
    }

    .wishlist-grid {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(92px, 1fr));
      gap: 1.2rem 0.75rem;
    }

    .wishlist-item {
      display: flex;
      flex-direction: column;
      align-items: center;
      text-align: center;
      cursor: pointer;
      padding: 0.5rem 0.25rem;
      border-radius: 1.15rem;
      transition: transform 0.24s cubic-bezier(0.22, 1, 0.36, 1), background 0.24s ease;
    }

    .wishlist-item:hover {
      transform: translateY(-4px);
      background: rgba(47,33,49, 0.05);
    }

    .wishlist-item:active {
      transform: scale(0.94);
    }

    /* Sculpted Liquid Glass Squircle Pedestal for Local 3D Icons */
    .wishlist-item .icon {
      position: relative;
      width: 64px;
      height: 64px;
      flex: 0 0 64px;
      border-radius: 1.3rem;
      display: flex;
      align-items: center;
      justify-content: center;
      background: linear-gradient(
        145deg,
        rgba(47,33,49, 0.16) 0%,
        rgba(255, 255, 255, 0.42) 25%,
        rgba(47, 33, 49, 0.12) 85%
      ) !important;
      border: 1.2px solid rgba(47,33,49, 0.16);
      border-top-color: #FFFFFF;
      box-shadow:
        0 12px 24px -6px rgba(47,33,49, 0.16),
        inset 0 1.5px 2px #FFFFFF,
        inset 0 -3px 8px rgba(47,33,49, 0.08);
      backdrop-filter: blur(16px) saturate(180%);
      -webkit-backdrop-filter: blur(16px) saturate(180%);
      transition: transform 0.25s ease, box-shadow 0.25s ease, border-color 0.25s ease;
    }

    .wishlist-item .icon img {
      width: 44px;
      height: 44px;
      object-fit: contain;
      display: block;
      filter: drop-shadow(0 6px 8px rgba(47,33,49, 0.24));
      transition: transform 0.28s cubic-bezier(0.22, 1, 0.36, 1);
    }

    .wishlist-item:hover .icon {
      border-color: var(--plum);
      box-shadow:
        0 16px 28px -6px rgba(47,33,49, 0.24),
        0 0 0 3px rgba(47,33,49, 0.08),
        inset 0 1.5px 2px #FFFFFF;
    }

    .wishlist-item:hover .icon img {
      transform: scale(1.1) translateY(-2px);
    }

    .wishlist-item span {
      font-size: 0.76rem;
      font-weight: 600;
      color: var(--plum);
      margin-top: 0.55rem;
      line-height: 1.32;
    }

    /* ==========================================================================
       5. GLOBAL NETWORKS SLIDER
       ========================================================================== */
    .network-section {
      margin-bottom: 1.5rem;
    }

    .network-slider {
      display: flex;
      gap: 14px;
      overflow-x: auto;
      padding: 6px 2px 16px;
      scroll-snap-type: x mandatory;
      -webkit-overflow-scrolling: touch;
      scrollbar-width: none;
    }

    .network-slider::-webkit-scrollbar {
      display: none;
    }

    .network-card {
      flex: 0 0 auto;
      width: 152px;
      padding: 12px 10px;
      text-align: center;
      scroll-snap-align: start;
      border-radius: 1.25rem;
      background: linear-gradient(155deg, rgba(255, 255, 255, 0.58), rgba(255, 255, 255, 0.32));
      border: 1px solid rgba(255, 255, 255, 0.76);
      border-top-color: var(--specular-top);
      box-shadow: 0 12px 28px -8px rgba(47,33,49, 0.11), inset 0 1px 1px var(--specular-top);
      -webkit-backdrop-filter: var(--blur-ios);
      backdrop-filter: var(--blur-ios);
      transition: transform 0.25s ease, border-color 0.25s ease;
    }

    .network-card:hover {
      transform: translateY(-3px);
      border-color: rgba(47,33,49, 0.28);
    }

    .network-logo-wrap {
      background: rgba(255, 255, 255, 0.90);
      border: 1px solid rgba(47,33,49, 0.06);
      border-radius: 0.75rem;
      padding: 8px 10px;
      height: 44px;
      display: flex;
      align-items: center;
      justify-content: center;
      margin-bottom: 10px;
      box-shadow: 0 3px 8px rgba(47,33,49, 0.04);
    }

    .network-logo-wrap img {
      max-width: 100%;
      max-height: 28px;
      object-fit: contain;
      display: block;
    }

    .network-title {
      font-weight: 700;
      font-size: 0.85rem;
      margin-bottom: 6px;
      color: var(--plum);
    }

    .network-rating {
      font-size: 0.74rem;
      font-weight: 600;
      color: var(--plum);
      background: var(--gold-soft);
      border: 1px solid rgba(47, 33, 49, 0.20);
      padding: 3px 10px;
      border-radius: 999px;
      display: inline-flex;
      align-items: center;
      gap: 4px;
    }

    .network-rating i {
      color: var(--gold-rich);
      font-size: 0.7rem;
    }

    /* ==========================================================================
       6. SOCIAL SECTION
       ========================================================================== */
    .social-section {
      padding: 1.25rem 1rem;
      text-align: center;
      border-radius: 1.35rem;
      background: var(--glass-light);
      border: 1px solid rgba(255, 255, 255, 0.76);
      border-top-color: var(--specular-top);
      box-shadow: 0 14px 32px -8px rgba(47,33,49, 0.10), inset 0 1px 1px var(--specular-top);
      -webkit-backdrop-filter: var(--blur-ios);
      backdrop-filter: var(--blur-ios);
    }

    .social-section h3 {
      font-family: "Figtree", system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif;
      font-size: 1.35rem;
      font-weight: 700;
      color: var(--plum);
      margin: 0 0 14px 0;
    }

    .social-links {
      display: flex;
      justify-content: center;
      gap: 14px;
      flex-wrap: wrap;
    }

    .social-glass-btn {
      width: 46px;
      height: 46px;
      border-radius: 14px;
      display: inline-flex;
      align-items: center;
      justify-content: center;
      background: rgba(255, 255, 255, 0.62);
      border: 1px solid rgba(255, 255, 255, 0.88);
      box-shadow: 0 6px 16px rgba(47,33,49, 0.08);
      transition: transform 0.22s ease, border-color 0.22s ease, background 0.22s ease;
    }

    .social-glass-btn:hover {
      transform: translateY(-3px) scale(1.04);
      background: #FFFFFF;
      border-color: var(--plum);
    }

    .social-glass-btn img {
      width: 28px;
      height: 28px;
      display: block;
    }

    /* ==========================================================================
       7. TRANSPARENT #2F2131 PURPLE iOS FLOATING LIQUID GLASS BOTTOM NAV
       ========================================================================== */
    .bottom-nav,
    nav.bottom-nav,
    footer.bottom-nav {
      position: fixed !important;
      left: 12px !important;
      right: 12px !important;
      bottom: calc(12px + env(safe-area-inset-bottom, 0px)) !important;
      max-width: 656px !important;
      margin: 0 auto !important;
      border-radius: 2.1rem !important;
      padding: 7px 12px !important;
      background: linear-gradient(
        165deg,
        rgba(47,33,49, 0.64) 0%,
        rgba(47,33,49, 0.46) 100%
      ) !important;
      border: 1px solid rgba(255, 255, 255, 0.42) !important;
      border-top-color: rgba(255, 255, 255, 0.68) !important;
      box-shadow:
        0 20px 44px -6px rgba(47,33,49, 0.36),
        inset 0 1.5px 1px rgba(255, 255, 255, 0.56),
        inset 0 -1.5px 2px rgba(255, 255, 255, 0.28) !important;
      -webkit-backdrop-filter: var(--blur-ios) !important;
      backdrop-filter: var(--blur-ios) !important;
      z-index: 1002 !important;
    }

    .bottom-nav .nav-item,
    .nav-item {
      color: rgba(255, 255, 255, 0.88) !important;
      text-shadow: 0 1px 3px rgba(47,33,49, 0.55);
      border-radius: 1.45rem !important;
      transition: all 0.25s cubic-bezier(0.22, 1, 0.36, 1) !important;
    }

    .bottom-nav .nav-item i,
    .nav-item i {
      color: inherit !important;
    }

    .bottom-nav .nav-item.active,
    .nav-item.active {
      color: #FFFFFF !important;
      font-weight: 700 !important;
      background: linear-gradient(
        145deg,
        rgba(47,33,49, 0.45),
        rgba(255, 255, 255, 0.22)
      ) !important;
      border: 1px solid rgba(255, 255, 255, 0.46) !important;
      box-shadow:
        0 4px 12px rgba(47,33,49, 0.24),
        inset 0 1px 0 rgba(255, 255, 255, 0.55) !important;
    }

    .bottom-nav .nav-item.active i,
    .nav-item.active i {
      color: #FFFFFF !important;
    }

    /* Theme-Matched #2F2131 + Gold Liquid Glass Center Button */
    .bottom-nav .center-btn,
    .center-btn {
      background: linear-gradient(
        145deg,
        rgba(47,33,49, 0.90) 0%,
        rgba(47,33,49, 0.82) 100%
      ) !important;
      color: #FFFFFF !important;
      border: 2px solid #FFFFFF !important;
      box-shadow:
        0 12px 26px rgba(47,33,49, 0.45),
        0 0 0 3px rgba(255, 255, 255, 0.32),
        inset 0 1.5px 1.5px rgba(255, 255, 255, 0.52) !important;
      backdrop-filter: blur(18px) saturate(200%) !important;
      -webkit-backdrop-filter: blur(18px) saturate(200%) !important;
      transition: transform 0.22s ease, box-shadow 0.22s ease !important;
    }

    .bottom-nav .center-btn:hover,
    .center-btn:hover {
      transform: translateY(-2px) scale(1.04);
      box-shadow:
        0 14px 30px rgba(47,33,49, 0.55),
        0 0 0 3px rgba(47, 33, 49, 0.25),
        inset 0 1.5px 1.5px rgba(255, 255, 255, 0.65) !important;
    }

    .bottom-nav .center-btn i,
    .center-btn i {
      color: #FFFFFF !important;
      text-shadow: 0 2px 6px rgba(0, 0, 0, 0.35) !important;
    }

    /* ==========================================================================
       8. TRANSPARENT #2F2131 FLOATING COPILOT LIQUID ORB
       ========================================================================== */
    .copilot-float {
      position: fixed;
      bottom: 102px;
      right: 18px;
      z-index: 999;
      width: 74px;
      height: 74px;
      border-radius: 50%;
      background: linear-gradient(145deg, rgba(47,33,49, 0.64), rgba(47,33,49, 0.2));
      border: 1.5px solid rgba(255, 255, 255, 0.45);
      border-top-color: rgba(255, 255, 255, 0.72);
      box-shadow:
        0 14px 30px rgba(47,33,49, 0.30),
        inset 0 2px 4px rgba(255, 255, 255, 0.50);
      -webkit-backdrop-filter: var(--blur-ios);
      backdrop-filter: var(--blur-ios);
      display: flex;
      align-items: center;
      justify-content: center;
      flex-direction: column;
      cursor: grab;
      user-select: none;
      touch-action: none;
      transition: transform 0.2s ease, box-shadow 0.2s ease;
    }

    .copilot-float:active {
      cursor: grabbing;
      transform: scale(0.95);
    }

    .copilot-float img {
      width: 32px;
      height: 32px;
      pointer-events: none;
    }

    .copilot-float span {
      font-size: 10.5px;
      font-weight: 600;
      letter-spacing: 0.03em;
      color: #FFFFFF;
      text-shadow: 0 1px 3px rgba(47,33,49, 0.55);
      margin-top: 3px;
      pointer-events: none;
    }

    /* Loader Overlay */
    #loadingOverlay {
      position: fixed;
      inset: 0;
      background: var(--bg-base);
      z-index: 9999;
      display: flex;
      align-items: center;
      justify-content: center;
      transition: opacity 0.35s ease, visibility 0.35s ease;
    }

    .spinner {
      width: 46px;
      height: 46px;
      border: 3px solid rgba(47,33,49, 0.14);
      border-top-color: var(--plum);
      border-radius: 50%;
      animation: spin 0.9s linear infinite;
    }

    @keyframes spin {
      to { transform: rotate(360deg); }
    }

    body.loaded #loadingOverlay {
      opacity: 0;
      visibility: hidden;
      pointer-events: none;
    }

    @media (max-width: 420px) {
      .container {
        padding: 0.85rem 0.85rem 1.25rem;
      }
      .wishlist {
        padding: 1.05rem 0.9rem;
      }
      .wishlist-grid {
        grid-template-columns: repeat(3, 1fr);
      }
    }
  </style>
</head>
<body>

  <div id="loadingOverlay">
    <div class="spinner"></div>
  </div>

  <?php
    include('header.php');
    include('bottom-nav.html');
  ?>

  <!-- Floating Copilot Orb -->
  <div class="copilot-float" id="copilotIcon">
    <img src="asset/microsoft-copilot.png" alt="Copilot AI">
    <span>Copilot</span>
  </div>

  <div class="container">
    <!-- Banner -->
    <div class="banner-wrapper">
      <img class="banner-image" src="https://tsunapp.talisman.co.id/files/Templates/asset/TeAM.png" alt="TeAM">
    </div>

    <!-- Executive Menu Card (Local /asset/ 3D Icons) -->
    <div class="wishlist">
      <h3 class="section-heading">Executive Menu</h3>
      <div class="wishlist-grid">
        <?php foreach ($menus as $menu): ?>
          <?php 
            $label = $menu['menu_name'] ?? $menu['name'] ?? 'Menu';
            $link = htmlspecialchars($menu['link'] ?? '#', ENT_QUOTES, 'UTF-8');
          ?>
          <div onclick="window.location='<?php echo $link; ?>'" class="wishlist-item">
            <div class="icon">
              <?php echo getEditorialMenuIcon($label); ?>
            </div>
            <span><?php echo htmlspecialchars($label); ?></span>
          </div>
        <?php endforeach; ?>
      </div>
    </div>

    <!-- Global Networks -->
    <div class="network-section">
      <h3 class="section-heading">Our Global Networks</h3>
      <div class="network-slider">
        <div class="network-card">
          <div class="network-logo-wrap">
            <img src="https://tsunapp.talisman.co.id/files/Templates/asset/aesis-logo.png" alt="Aesis">
          </div>
          <div class="network-title">Aesis</div>
          <div class="network-rating"><i class="fas fa-star"></i></div>
        </div>

        <div class="network-card">
          <div class="network-logo-wrap">
            <img src="https://tsunapp.talisman.co.id/files/Templates/asset/IBN-Logo.png" alt="Euribron">
          </div>
          <div class="network-title">International Broker Network</div>
          <div class="network-rating"><i class="fas fa-star"></i></div>
        </div>

        <div class="network-card">
          <div class="network-logo-wrap">
            <img src="https://tsunapp.talisman.co.id/files/Templates/asset/GBN logo.jpg" alt="GBN">
          </div>
          <div class="network-title">GBN</div>
          <div class="network-rating"><i class="fas fa-star"></i></div>
        </div>

        <div class="network-card">
          <div class="network-logo-wrap">
            <img src="https://tsunapp.talisman.co.id/files/Templates/asset/trc.png" alt="TrustRC">
          </div>
          <div class="network-title">TrustRC</div>
          <div class="network-rating"><i class="fas fa-star"></i></div>
        </div>

        <div class="network-card">
          <div class="network-logo-wrap">
            <img src="https://tsunapp.talisman.co.id/files/Templates/asset/UNIBA-Partners.jpg" alt="UNIBA">
          </div>
          <div class="network-title">UNIBA</div>
          <div class="network-rating"><i class="fas fa-star"></i></div>
        </div>

        <div class="network-card">
          <div class="network-logo-wrap">
            <img src="https://tsunapp.talisman.co.id/files/Templates/asset/WBN-logo.png" alt="WBN">
          </div>
          <div class="network-title">WBN</div>
          <div class="network-rating"><i class="fas fa-star"></i></div>
        </div>


        <div class="network-card">
          <div class="network-logo-wrap">
            <img src="https://tsunapp.talisman.co.id/files/Templates/asset/wing-logo-green.png" alt="WBN">
          </div>
          <div class="network-title">WING</div>
          <div class="network-rating"><i class="fas fa-star"></i></div>
        </div>



      </div>
    </div>

    <!-- Social Links -->
    <div class="social-section">
      <h3>Connect with Us</h3>
      <div class="social-links">
        <a href="https://www.facebook.com/talismanbrokers"
           target="_blank" rel="noopener noreferrer" aria-label="Facebook"
           class="social-glass-btn">
          <img src="https://img.icons8.com/fluency/48/facebook-new.png" alt="Facebook">
        </a>

        <a href="https://www.instagram.com/talismanbrokers"
           target="_blank" rel="noopener noreferrer" aria-label="Instagram"
           class="social-glass-btn">
          <img src="https://img.icons8.com/fluency/48/instagram-new.png" alt="Instagram">
        </a>

        <a href="https://www.linkedin.com/company/pt-talisman-insurance-brokers"
           target="_blank" rel="noopener noreferrer" aria-label="LinkedIn"
           class="social-glass-btn">
          <img src="https://img.icons8.com/fluency/48/linkedin.png" alt="LinkedIn">
        </a>
      </div>
    </div>
  </div>

  <script>
    window.addEventListener("load", function () {
      document.body.classList.add("loaded");
    });

    // Enforce transparent #2F2131 liquid glass on header, bottom-nav, and center-btn
    window.addEventListener('DOMContentLoaded', () => {
      const headerEl = document.querySelector('#headerBar, header, .header');
      if (headerEl) {
        headerEl.style.setProperty('background', 'linear-gradient(180deg, rgba(47,33,49, 0.62) 0%, rgba(47,33,49, 0.44) 100%)', 'important');
        headerEl.style.setProperty('backdrop-filter', 'blur(26px) saturate(230%)', 'important');
        headerEl.style.setProperty('-webkit-backdrop-filter', 'blur(26px) saturate(230%)', 'important');
      }

      const navEl = document.querySelector('.bottom-nav, nav.bottom-nav, footer.bottom-nav');
      if (navEl) {
        navEl.style.setProperty('background', 'linear-gradient(165deg, rgba(47,33,49, 0.64) 0%, rgba(47,33,49, 0.46) 100%)', 'important');
        navEl.style.setProperty('backdrop-filter', 'blur(26px) saturate(230%)', 'important');
        navEl.style.setProperty('-webkit-backdrop-filter', 'blur(26px) saturate(230%)', 'important');
      }

      const centerBtn = document.querySelector('.bottom-nav .center-btn, .center-btn');
      if (centerBtn) {
        centerBtn.style.setProperty('background', 'linear-gradient(145deg, rgba(47,33,49, 0.90) 0%, rgba(47,33,49, 0.82) 100%)', 'important');
        centerBtn.style.setProperty('border', '2px solid #FFFFFF', 'important');
      }
    });

    // Draggable Copilot with click vs. drag separation
    const copilot = document.getElementById("copilotIcon");
    let offsetX = 0, offsetY = 0, isDragging = false, hasMoved = false;

    const startDrag = (clientX, clientY) => {
      isDragging = true;
      hasMoved = false;
      offsetX = clientX - copilot.offsetLeft;
      offsetY = clientY - copilot.offsetTop;
    };

    const onDrag = (clientX, clientY) => {
      if (!isDragging) return;
      hasMoved = true;
      copilot.style.left = `${clientX - offsetX}px`;
      copilot.style.top = `${clientY - offsetY}px`;
      copilot.style.right = 'auto';
      copilot.style.bottom = 'auto';
    };

    const endDrag = () => {
      if (isDragging && !hasMoved) {
        window.location.href = 'https://short.talisman.co.id/TeRA';
      }
      isDragging = false;
    };

    copilot.addEventListener('mousedown', (e) => startDrag(e.clientX, e.clientY));
    document.addEventListener('mousemove', (e) => onDrag(e.clientX, e.clientY));
    document.addEventListener('mouseup', endDrag);

    copilot.addEventListener('touchstart', (e) => {
      const touch = e.touches[0];
      startDrag(touch.clientX, touch.clientY);
    }, { passive: true });

    document.addEventListener('touchmove', (e) => {
      if (!isDragging) return;
      const touch = e.touches[0];
      onDrag(touch.clientX, touch.clientY);
    }, { passive: true });

    document.addEventListener('touchend', endDrag);
  </script>
</body>
</html>