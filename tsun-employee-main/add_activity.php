<!DOCTYPE html>
<html lang="en">

<head>

<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">

<title>Add Activity</title>

<link href="https://fonts.googleapis.com/css2?family=Figtree:wght@300;400;500;600;700;800&display=swap"
      rel="stylesheet">

<script src="https://cdn.jsdelivr.net/npm/sweetalert2@11"></script>

<style>

:root{
    --plum:#2F2131;
    --gold:#2F2131;
}

*{
    box-sizing:border-box;
}

body{
    margin:0;
    padding:20px;
    padding-bottom:80px;

    font-family: "Figtree", system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif;

    background:
      radial-gradient(circle at 86% 5%, rgba(47,33,49,.22), transparent 38%),
      radial-gradient(circle at 14% 16%, rgba(47, 33, 49, 0.14), transparent 36%),
      radial-gradient(circle at 18% 58%, rgba(47,33,49,.14), transparent 44%),
      radial-gradient(circle at 82% 88%, rgba(47,33,49,.24), transparent 42%),
      linear-gradient(
          165deg,
          #FFFFFF 0%,
          #FFFFFF 55%,
          #FFFFFF 100%
      );
}

.page-header{
    max-width:1100px;
    margin:0 auto 24px;

    display:flex;
    justify-content:space-between;
    align-items:center;
}

.page-title{
    margin:0;
    font-size:2rem;
    font-weight:800;
    color:var(--plum);
}

.page-subtitle{
    color:#726B74;
    margin-top:6px;
}

.header-icon{
    width:58px;
    height:58px;

    display:flex;
    justify-content:center;
    align-items:center;

    border-radius:18px;

    color:#FFFFFF;
    font-size:24px;

    border:2px solid #FFFFFF;

    background:
      linear-gradient(
        145deg,
        rgba(47,33,49,.92),
        rgba(47,33,49,.82)
      );
}

.container{

    max-width:1100px;
    margin:auto;

    padding:28px;

    border-radius:32px;

    background:
      linear-gradient(
        145deg,
        rgba(255,255,255,.58),
        rgba(255,255,255,.18)
      );

    border:1px solid rgba(255,255,255,.90);

    backdrop-filter:blur(24px);
    -webkit-backdrop-filter:blur(24px);

    box-shadow:
      0 20px 40px rgba(47,33,49,.10),
      inset 0 1px 1px rgba(255,255,255,.95);
}

section{
    margin-bottom:28px;
}

.section-title{

    font-size:1.1rem;
    font-weight:700;

    color:var(--plum);

    margin-bottom:16px;

    padding-bottom:8px;

    border-bottom:
      1px solid rgba(47,33,49,.08);
}

.form-grid{

    display:grid;

    grid-template-columns:
        repeat(auto-fit,minmax(260px,1fr));

    gap:14px;
}

input,
textarea,
select{

    width:100%;

    padding:14px 16px;

    border-radius:18px;

    border:1px solid rgba(255,255,255,.80);

    background:
      rgba(255,255,255,.65);

    color:var(--plum);

    font-size:14px;

    outline:none;

    backdrop-filter:blur(10px);
}

input:focus,
textarea:focus,
select:focus{

    border-color:var(--gold);

    box-shadow:
      0 0 0 4px rgba(47,33,49,.12);
}

textarea{
    resize:vertical;
}

.form-actions{

    display:flex;
    gap:14px;

    margin-top:26px;
}

.btn-submit{

    flex:1;

    height:56px;

    border:none;

    border-radius:20px;

    color:white;

    font-weight:700;

    cursor:pointer;

    background:
      linear-gradient(
        145deg,
        rgba(47,33,49,.95),
        rgba(47,33,49,.82)
      );

    border:2px solid #FFFFFF;
}

.btn-cancel{

    flex:1;

    height:56px;

    display:flex;
    justify-content:center;
    align-items:center;

    text-decoration:none;

    border-radius:20px;

    color:var(--plum);

    font-weight:700;

    background:
      rgba(255,255,255,.65);

    border:1px solid rgba(255,255,255,.85);
}

.swal2-popup{
    border-radius:28px !important;
}

.swal2-confirm{
    background:#2F2131 !important;
}

@media(max-width:768px){

    .form-actions{
        flex-direction:column;
    }

    .container{
        padding:20px;
    }

    .page-title{
        font-size:1.7rem;
    }
}

</style>

</head>

<body>

<div class="page-header">

    <div>
        <h1 class="page-title">
            Add Activity
        </h1>

        <div class="page-subtitle">
            Create New Marketing Opportunity
        </div>
    </div>

    <div class="header-icon">
        📈
    </div>

</div>

<div class="container">

<form method="POST" onsubmit="return validateForm();">

<section>

<div class="section-title">
Business Information
</div>

<div class="form-grid">

<input type="text" name="producer" placeholder="Producer" required>

<input type="text" name="business_development" placeholder="Business Development" required>

<select name="type_of_business" required>
    <option value="">-- Select Business Type --</option>
    <option value="Cross Selling">Cross Selling</option>
    <option value="Direct">Direct</option>
    <option value="Bank">Bank</option>
    <option value="Agent">Agent</option>
</select>

<input type="text" name="client_prospect_name" placeholder="Client / Prospect Name" required>

<input type="text" name="class_of_business" placeholder="Class of Business">

<input type="text" name="placement_handler" placeholder="Placement Handler">

<input type="date" name="effective_date">

<input type="text" name="curr" placeholder="Currency (USD/IDR)">

</div>

</section>

<section>

<div class="section-title">
Premium & Brokerage
</div>

<div class="form-grid">

<input type="number" name="estimated_premium" placeholder="Estimated Premium" step="0.01">

<input type="number" name="percent_brokerage" placeholder="Brokerage (%)" step="0.01">

<input type="number" name="estimated_brokerage" placeholder="Estimated Brokerage" step="0.01">

<input type="text" name="existing_insurer" placeholder="Existing Insurer">

<input type="text" name="existing_broker" placeholder="Existing Broker">

<input type="number" name="closing_possibility" placeholder="Closing Possibility (%)">

</div>

</section>

<section>

<div class="section-title">
Proposal & Status
</div>

<div class="form-grid">

<input type="date" name="submit_tsun">

<input type="text" name="proposal_status" placeholder="Proposal Status">

<input type="text" name="status" placeholder="Status (Open / Bind / Loss)">

<textarea name="remark"
          rows="5"
          placeholder="Remark / Notes"></textarea>

</div>

</section>

<div class="form-actions">

<button type="submit" class="btn-submit">
    Save Activity
</button>

<a href="activity.php" class="btn-cancel">
    Cancel
</a>

</div>

</form>

</div>

<script>

function validateForm(){

    const requiredFields = [
        'producer',
        'business_development',
        'client_prospect_name'
    ];

    for(let name of requiredFields){

        const field =
            document.querySelector(
                `[name="${name}"]`
            );

        if(!field.value.trim()){

            Swal.fire({
                icon:'warning',
                title:'Missing Information',
                text:name.replaceAll('_',' ') + ' is required.',
                confirmButtonColor:'#2F2131'
            });

            field.focus();

            return false;
        }
    }

    return true;
}

</script>

</body>
</html>