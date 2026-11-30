<?php
session_start();
require 'db.php';

$error = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
  $email = $_POST['email'];
  $password = $_POST['password'];

  $stmt = $conn->prepare("SELECT * FROM m_login WHERE email = ? AND password = ?");
  $stmt->bind_param("ss", $email, $password);
  $stmt->execute();
  $result = $stmt->get_result();

  if ($result->num_rows === 1) {
    $_SESSION['email'] = $email;
    header("Location: dashboard.php");
    exit;
  } else {
    $error = "Invalid email or password.";
  }
}
?>
<!DOCTYPE html>
<html lang="en">
<head>
  <meta charset="UTF-8" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0"/>
  <title>Login</title>
  <link href="https://fonts.googleapis.com/css2?family=Figtree:wght@300;400;500;600;700;800&display=swap" rel="stylesheet"/>
  <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
  <style>
    * {
      box-sizing: border-box;
    }
    body {
      margin: 0;
      padding: 0;
      font-family: "Figtree", system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif;
      background: url('https://app1.talisman.host/blue.jpeg') no-repeat center center fixed;
      background-size: cover;
    }
    .login-container {
      background: rgba(255, 255, 255, 0.15);
      backdrop-filter: blur(8px);
      max-width: 400px;
      margin: 10vh auto;
      padding: 2rem;
      border-radius: 1rem;
      color: white;
      box-shadow: 0 8px 24px rgba(0,0,0,0.2);
    }
    .login-container .logo {
      text-align: center;
      margin-bottom: 1rem;
    }
    .login-container img {
      width: 60px;
      height: 60px;
    }
    h2 {
      text-align: center;
      margin: 0;
    }
    .subtitle {
      text-align: center;
      margin-bottom: 1.5rem;
      font-size: 0.9rem;
    }
    .form-group {
      margin-bottom: 1rem;
      position: relative;
    }
    .form-group input {
      width: 100%;
      padding: 0.75rem 1rem;
      border-radius: 0.5rem;
      border: none;
      background: rgba(255, 255, 255, 0.2);
      color: white;
      font-size: 1rem;
    }
    .form-group input::placeholder {
      color: #ddd;
    }
    .forgot {
      text-align: right;
      font-size: 0.8rem;
      margin-top: -0.5rem;
      margin-bottom: 1rem;
      color: #eee;
      cursor: pointer;
    }
    .btn-login {
      width: 100%;
      padding: 0.75rem;
      border: none;
      background-color: #0097b2;
      color: white;
      border-radius: 0.5rem;
      font-weight: bold;
      cursor: pointer;
      transition: background-color 0.2s;
    }
    .btn-login:hover {
      background-color: #007b94;
    }
  </style>
</head>
<body>
  <div class="login-container">
    <div class="logo">
      <img src="https://cdn-icons-png.flaticon.com/512/3075/3075977.png" alt="Logo"/>
    </div>
    <h2>Hello</h2>
    <p class="subtitle">Sign into your Account</p>

    <form method="POST" action="">
      <div class="form-group">
        <input type="email" name="email" placeholder="Email ID*" required />
      </div>
      <div class="form-group">
        <input type="password" name="password" placeholder="Password*" required />
      </div>
      <div class="forgot">Forgot your Password?</div>
      <button type="submit" class="btn-login">Login</button>
    </form>
  </div>

  <?php if ($error): ?>
    <script>
      Swal.fire({
        icon: 'error',
        title: 'Login Failed',
        text: '<?php echo $error; ?>',
      });
    </script>
  <?php endif; ?>
</body>
</html>
