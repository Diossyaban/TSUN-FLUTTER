<?php

$module = $_GET['module'] ?? '';

$titles = [
    'letter'   => 'e-Letter',
    'form'     => 'e-Form',
    'booking'  => 'e-Booking',
    'delivery' => 'e-Delivery',
    'library'  => 'e-Library'
];

$title = $titles[$module] ?? 'T-Office';

?>
<!DOCTYPE html>
<html lang="id">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title><?= htmlspecialchars($title) ?></title>
  <link href="https://fonts.googleapis.com/css2?family=Figtree:wght@300;400;500;600;700;800&display=swap" rel="stylesheet">
  <style>
    body {
      margin: 0;
      padding: 1.5rem;
      background: #FFFFFF;
      color: #2F2131;
      font-family: "Figtree", system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif;
    }

    h1 {
      font-size: 1.5rem;
      font-weight: 600;
      margin: 0 0 0.75rem;
    }

    a {
      color: #2F2131;
      font-weight: 600;
      text-decoration: none;
    }

    a:hover {
      text-decoration: underline;
    }
  </style>
</head>
<body>
  <h1><?= htmlspecialchars($title) ?></h1>
  <a href="t-office.php">← Back</a>
</body>
</html>
