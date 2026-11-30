<?php
require 'db.php';

$id = isset($_GET['id']) ? intval($_GET['id']) : 0;
$data = $conn->query("SELECT * FROM m_activity WHERE id=$id")->fetch_assoc();

if ($_SERVER["REQUEST_METHOD"] == "POST") {
  $stmt = $conn->prepare("UPDATE m_activity SET
    producer=?, business_development=?, type_of_business=?, client_prospect_name=?, class_of_business=?,
    placement_handler=?, effective_date=?, curr=?, estimated_premium=?, percent_brokerage=?, estimated_brokerage=?,
    existing_insurer=?, existing_broker=?, closing_possibility=?, submit_tsun=?, proposal_status=?, status=?, remark=?
    WHERE id=?");

  $stmt->bind_param("ssssssssdddsssssssi",
    $_POST['producer'], $_POST['business_development'], $_POST['type_of_business'], $_POST['client_prospect_name'], $_POST['class_of_business'],
    $_POST['placement_handler'], $_POST['effective_date'], $_POST['curr'], $_POST['estimated_premium'], $_POST['percent_brokerage'],
    $_POST['estimated_brokerage'], $_POST['existing_insurer'], $_POST['existing_broker'], $_POST['closing_possibility'],
    $_POST['submit_tsun'], $_POST['proposal_status'], $_POST['status'], $_POST['remark'], $id);

  $stmt->execute();
  echo "<script>alert('Activity updated successfully!'); window.location='activity.php';</script>";
  exit;
}
?>

<!DOCTYPE html>
<html>
<head>
  <meta charset="UTF-8">
  <title>Edit Activity</title>
  <link href="https://fonts.googleapis.com/css2?family=Figtree:wght@300;400;500;600;700;800&display=swap" rel="stylesheet" />
  <meta name="viewport" content="width=device-width, initial-scale=1.0" />

  <script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>
  <style>
    body {
      margin: 0;
      font-family: "Figtree", system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif;
      background: #FFFFFF;
      padding: 2rem;
    }

    .container {
  max-width: 700px; /* atau 750px sesuai selera */
  width: 90%;
  margin: auto;
  background: white;
  border-radius: 1rem;
  padding: 2rem;
  box-shadow: 0 8px 30px rgba(0, 0, 0, 0.1);
  overflow-x: hidden;
}

    h2 {
      text-align: center;
      color: #0d47a1;
      margin-bottom: 2rem;
    }

    section {
      margin-bottom: 2rem;
    }

    section h3 {
      color: #333;
      margin-bottom: 1rem;
      border-bottom: 1px solid #eee;
      padding-bottom: 0.5rem;
    }

    .form-grid {
      display: grid;
      grid-template-columns: repeat(auto-fit, minmax(280px, 1fr));
      gap: 1rem;
    }

    input, textarea {
  width: 100%;
  max-width: 100%;
  padding: 0.8rem;
  border: 1px solid #ccc;
  border-radius: 0.5rem;
  font-size: 0.95rem;
  overflow-wrap: break-word;
  box-sizing: border-box;
}

    input:focus, textarea:focus {
      border-color: #0d47a1;
      outline: none;
      box-shadow: 0 0 0 2px rgba(13, 71, 161, 0.1);
    }

    .form-actions {
      display: flex;
      gap: 1rem;
      margin-top: 2rem;
      justify-content: center;
    }

    .btn-submit {
      background: #0d47a1;
      color: white;
      padding: 0.8rem 2rem;
      border: none;
      border-radius: 0.5rem;
      font-weight: 600;
      cursor: pointer;
    }
   .btn-cancel {
      background: #6e7881;
      color: white;
      padding: 0.8rem 2rem;
      border: none;
      border-radius: 0.5rem;
      font-weight: 600;
      cursor: pointer;
      display: block;
  text-align: center;
  text-decoration: none;
    }
    

    @media (max-width: 600px) {
      .form-actions {
        flex-direction: column;
      }
      
    }

    @media (max-width: 480px) {
  input, textarea {
    font-size: 0.95rem;
    padding: 0.7rem;
  }

  .container {
    padding: 1rem;
  }
}

@media (max-width: 768px) {
  .container {
    max-width: 95%;
    padding: 1.5rem;
  }
}
select {
  width: 100%;
  padding: 0.75rem 1rem;
  font-size: 1rem;
  border-radius: 0.5rem;
  border: 1px solid #ccc;
  font-family: "Figtree", system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif;
  appearance: none;
  background-color: #fff;
}
  </style>
</head>
<body>
  <div class="form-container">
    <h2>Edit Activity</h2>
    <form method="POST">
      <input name="producer" value="<?= $data['producer'] ?>" placeholder="Producer" required>
      <input name="business_development" value="<?= $data['business_development'] ?>" placeholder="Business Development">
      <input name="type_of_business" value="<?= $data['type_of_business'] ?>" placeholder="Type of Business">
      <input name="client_prospect_name" value="<?= $data['client_prospect_name'] ?>" placeholder="Client/Prospect Name">
      <input name="class_of_business" value="<?= $data['class_of_business'] ?>" placeholder="Class of Business">
      <input name="placement_handler" value="<?= $data['placement_handler'] ?>" placeholder="Placement Handler">
      <input type="date" name="effective_date" value="<?= $data['effective_date'] ?>">
      <input name="curr" value="<?= $data['curr'] ?>" placeholder="Currency (e.g. IDR)">
      <input type="number" step="0.01" name="estimated_premium" value="<?= $data['estimated_premium'] ?>" placeholder="Estimated Premium">
      <input type="number" step="0.01" name="percent_brokerage" value="<?= $data['percent_brokerage'] ?>" placeholder="Percent Brokerage (%)">
      <input type="number" step="0.01" name="estimated_brokerage" value="<?= $data['estimated_brokerage'] ?>" placeholder="Estimated Brokerage">
      <input name="existing_insurer" value="<?= $data['existing_insurer'] ?>" placeholder="Existing Insurer">
      <input name="existing_broker" value="<?= $data['existing_broker'] ?>" placeholder="Existing Broker">
      <input name="closing_possibility" value="<?= $data['closing_possibility'] ?>" placeholder="Closing Possibility">
      <input type="date" name="submit_tsun" value="<?= $data['submit_tsun'] ?>">
      <input name="proposal_status" value="<?= $data['proposal_status'] ?>" placeholder="Proposal Status">
      <input name="status" value="<?= $data['status'] ?>" placeholder="Status">
      <textarea name="remark" placeholder="Remark"><?= $data['remark'] ?></textarea>

      <div class="form-actions">
        <button type="submit" class="btn-submit">update</button>
        <a href="activity.php" class="btn-cancel">Cancel</a>
      </div>
    </form>
  </div>
</body>
</html>
