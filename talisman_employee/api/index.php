<?php
/**
 * Front controller for /api/*.
 *
 * Paths are the ones documented in FLUTTER_REBUILD_SPEC.md §6.2.
 */

declare(strict_types=1);

require __DIR__ . '/lib.php';

$method = strtoupper($_SERVER['REQUEST_METHOD'] ?? 'GET');
$uri    = parse_url($_SERVER['REQUEST_URI'] ?? '/', PHP_URL_PATH) ?: '/';
$base   = rtrim(str_replace('\\', '/', dirname($_SERVER['SCRIPT_NAME'] ?? '')), '/');
if ($base !== '' && strpos($uri, $base) === 0) {
    $uri = substr($uri, strlen($base));
}
$path = '/' . trim($uri, '/');

$OFFICE_SUMMARY = [
    ['key' => 'letter', 'title' => 'e-Letter', 'icon' => 'document', 'count' => 41, 'items' => [
        ['label' => 'Agreement', 'count' => 15],
        ['label' => 'Internal Memo', 'count' => 2],
        ['label' => 'Letterhead', 'count' => 12],
        ['label' => 'Minute of Meeting', 'count' => 7],
        ['label' => 'Power of Attorney', 'count' => 2],
        ['label' => 'Proposal', 'count' => 1],
        ['label' => 'Statement Letter', 'count' => 1],
    ]],
    ['key' => 'form', 'title' => 'e-Form', 'icon' => 'layers', 'count' => 8, 'items' => [
        ['label' => 'Operational', 'count' => 2],
        ['label' => 'Cash Receipt', 'count' => 2],
        ['label' => 'Settlement', 'count' => 2],
        ['label' => 'Attendance Approval', 'count' => 2],
    ]],
    ['key' => 'booking', 'title' => 'e-Booking', 'icon' => 'calendar', 'count' => 0, 'items' => []],
    ['key' => 'delivery', 'title' => 'e-Delivery', 'icon' => 'office', 'count' => 0, 'items' => []],
    ['key' => 'library', 'title' => 'e-Library', 'icon' => 'laptop', 'count' => 0, 'items' => []],
];

/* -------------------------------------------------------------------------
 * POST /auth/login
 * ---------------------------------------------------------------------- */
if ($method === 'POST' && $path === '/auth/login') {
    $input = body();
    $email = field($input, 'email');
    $password = field($input, 'password');
    if ($email === '' || $password === '') {
        fail('VALIDATION', 'Email dan password wajib diisi.');
    }

    // login.php only matches email + password; it never filters is_active.
    $stmt = db()->prepare('SELECT * FROM m_login WHERE email = ? LIMIT 1');
    $stmt->bind_param('s', $email);
    $row = stmt_result($stmt)->fetch_assoc();
    $stmt->close();

    if (!$row) {
        fail('AUTH_INVALID', 'Invalid email or password.', 401);
    }

    $stored = (string) $row['password'];
    $verified = password_verify($password, $stored);
    if (!$verified && hash_equals($stored, $password)) {
        // G6 — transparently replace the plaintext value with a bcrypt hash in
        // the existing column. No schema change.
        $verified = true;
        $hash = password_hash($password, PASSWORD_BCRYPT);
        $update = db()->prepare('UPDATE m_login SET password = ? WHERE username = ?');
        $username = (string) $row['username'];
        $update->bind_param('ss', $hash, $username);
        $update->execute();
        $update->close();
    }
    if (!$verified) {
        fail('AUTH_INVALID', 'Invalid email or password.', 401);
    }

    ok(null, [
        'token' => token_issue((string) $row['username'], (string) ($row['roleid'] ?? '1')),
        'user'  => user_payload($row),
    ]);
}

/* -------------------------------------------------------------------------
 * POST /auth/logout — stateless tokens, nothing to revoke server-side
 * ---------------------------------------------------------------------- */
if ($method === 'POST' && $path === '/auth/logout') {
    ok(null);
}

/* -------------------------------------------------------------------------
 * GET /me
 * ---------------------------------------------------------------------- */
if ($method === 'GET' && $path === '/me') {
    ok(user_payload(auth_user()));
}

/* -------------------------------------------------------------------------
 * GET /menus — existing stored procedure
 * ---------------------------------------------------------------------- */
if ($method === 'GET' && $path === '/menus') {
    $user = auth_user();
    $email = (string) $user['email'];
    $rows = [];
    $stmt = db()->prepare('CALL sp_get_user_menus_by_email(?)');
    if ($stmt) {
        $stmt->bind_param('s', $email);
        $result = stmt_result($stmt);
        while ($row = $result->fetch_assoc()) {
            $rows[] = [
                'menuName' => (string) ($row['menu_name'] ?? ''),
                'icon'     => (string) ($row['icon'] ?? ''),
                'link'     => (string) ($row['link'] ?? ''),
            ];
        }
        $stmt->close();
        db()->next_result();
    }
    ok($rows);
}

/* -------------------------------------------------------------------------
 * GET /profile — four-table join from profile.php
 * ---------------------------------------------------------------------- */
if ($method === 'GET' && $path === '/profile') {
    $user = auth_user();
    $email = (string) $user['email'];
    $stmt = db()->prepare(
        'SELECT DISTINCT l.username, l.fullname, l.email, l.m_employee_id,
                m.m_division_name, t.pic_employee_fullname, t.pic_employee_level,
                t.pic_employee_email
           FROM m_login l
           INNER JOIN m_mapping_disposition t ON t.by_employee_username = l.username
           INNER JOIN m_division m ON t.m_division_id = m.m_division_id
           INNER JOIN m_login x ON x.username = t.pic_employee_username AND x.is_active = 1
          WHERE l.email = ?'
    );
    $stmt->bind_param('s', $email);
    $result = stmt_result($stmt);

    $profile = null;
    $managers = [];
    while ($row = $result->fetch_assoc()) {
        if ($profile === null) {
            $profile = [
                'username'   => (string) $row['username'],
                'fullname'   => (string) $row['fullname'],
                'email'      => (string) $row['email'],
                'employeeId' => $row['m_employee_id'] !== null ? (string) $row['m_employee_id'] : null,
                'division'   => (string) $row['m_division_name'],
            ];
        }
        if (!empty($row['pic_employee_fullname'])) {
            $managers[] = [
                'fullname' => (string) $row['pic_employee_fullname'],
                'level'    => (string) $row['pic_employee_level'],
                'email'    => (string) $row['pic_employee_email'],
            ];
        }
    }
    $stmt->close();

    if ($profile === null) {
        $profile = user_payload($user);
    }
    ok(['user' => $profile, 'managers' => $managers]);
}

/* -------------------------------------------------------------------------
 * POST /attendance and POST /attendance/marketing
 * ---------------------------------------------------------------------- */
if ($method === 'POST' && ($path === '/attendance' || $path === '/attendance/marketing')) {
    $user = auth_user();
    $input = body();
    $isMarketing = $path === '/attendance/marketing';

    $lat = number_or_null($input, 'lat');
    $lng = number_or_null($input, 'lng');
    if ($lat === null || $lng === null) {
        fail('VALIDATION', 'Koordinat tidak valid.');
    }

    $distance = geo_distance($lat, $lng, -6.227920089300436, 106.80623240543774);
    if ($distance > 100) {
        fail(
            'GEO_OUT_OF_RANGE',
            'Jarak Anda ' . round($distance) . ' meter dari kantor (maks 100m)',
            400,
            ['distance' => round($distance, 2)]
        );
    }

    if ($isMarketing) {
        $hm = field($input, 'waktu');
        if (!preg_match('/^\d{2}:\d{2}$/', $hm)) {
            fail('VALIDATION', 'Jam absen tidak valid.');
        }
        $waktu = date('Y-m-d') . ' ' . $hm . ':00';
        $status = 'Masuk';
        $device = substr($_SERVER['HTTP_USER_AGENT'] ?? 'Flutter Marketing', 0, 190);
    } else {
        $waktu = field($input, 'waktu');
        $status = field($input, 'status');
        $device = field($input, 'device');
        if ($waktu === '' || $status === '' || $device === '') {
            fail('VALIDATION', 'Data absen belum lengkap.');
        }
        $timestamp = strtotime($waktu);
        if ($timestamp === false) {
            fail('VALIDATION', 'Waktu absen tidak valid.');
        }
        $waktu = date('Y-m-d H:i:s', $timestamp);
    }

    $keterangan = field($input, 'keterangan');
    $foto = field($input, 'foto');
    if ($foto === '') {
        fail('PHOTO_INVALID', 'Foto wajib diambil.');
    }
    $fotoPath = store_photo($foto);

    $email = (string) $user['email'];
    $stmt = db()->prepare(
        'INSERT INTO absen_log (email, waktu, lat, lng, status, device, keterangan, foto_path)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?)'
    );
    $stmt->bind_param('ssddssss', $email, $waktu, $lat, $lng, $status, $device, $keterangan, $fotoPath);
    if (!$stmt->execute()) {
        fail('SERVER', 'Absen gagal disimpan: ' . $stmt->error, 500);
    }
    $id = $stmt->insert_id;
    $stmt->close();

    ok(null, [
        'id'      => $id,
        'message' => 'Your attendance has been successfully submitted.',
    ]);
}

/* -------------------------------------------------------------------------
 * GET /attendance?month=&year=
 * ---------------------------------------------------------------------- */
if ($method === 'GET' && $path === '/attendance') {
    $user = auth_user();
    $month = (int) ($_GET['month'] ?? date('n'));
    $year = (int) ($_GET['year'] ?? date('Y'));
    $email = (string) $user['email'];

    $stmt = db()->prepare(
        'SELECT id, waktu, status, keterangan, lat, lng, device, foto_path
           FROM absen_log
          WHERE email = ? AND MONTH(waktu) = ? AND YEAR(waktu) = ?
          ORDER BY waktu DESC'
    );
    $stmt->bind_param('sii', $email, $month, $year);
    $rows = [];
    $result = stmt_result($stmt);
    while ($row = $result->fetch_assoc()) {
        $rows[] = [
            'id'         => (int) $row['id'],
            'waktu'      => (string) $row['waktu'],
            'status'     => (string) $row['status'],
            'keterangan' => (string) ($row['keterangan'] ?? ''),
            'lat'        => (float) $row['lat'],
            'lng'        => (float) $row['lng'],
            'device'     => (string) ($row['device'] ?? ''),
            'fotoUrl'    => $row['foto_path'] ? (string) $row['foto_path'] : null,
            'week'       => iso_week((string) $row['waktu']),
        ];
    }
    $stmt->close();
    ok($rows);
}

/* -------------------------------------------------------------------------
 * GET /attendance/export — same seven columns as download_absen.php
 * ---------------------------------------------------------------------- */
if ($method === 'GET' && $path === '/attendance/export') {
    $user = auth_user();
    $month = (int) ($_GET['month'] ?? date('n'));
    $year = (int) ($_GET['year'] ?? date('Y'));
    $email = (string) $user['email'];

    header('Content-Type: text/csv; charset=utf-8');
    header('Content-Disposition: attachment; filename=absen_' . $year . '_' . $month . '.csv');
    $out = fopen('php://output', 'w');
    fputcsv($out, ['Tanggal & Waktu', 'Status', 'Keterangan', 'Latitude', 'Longitude', 'Device', 'Foto']);

    $stmt = db()->prepare(
        'SELECT waktu, status, keterangan, lat, lng, device, foto_path
           FROM absen_log
          WHERE email = ? AND MONTH(waktu) = ? AND YEAR(waktu) = ?
          ORDER BY waktu ASC'
    );
    $stmt->bind_param('sii', $email, $month, $year);
    $result = stmt_result($stmt);
    while ($row = $result->fetch_assoc()) {
        fputcsv($out, [
            $row['waktu'],
            $row['status'],
            $row['keterangan'],
            $row['lat'],
            $row['lng'],
            $row['device'],
            $row['foto_path'],
        ]);
    }
    $stmt->close();
    fclose($out);
    exit;
}

/* -------------------------------------------------------------------------
 * GET|POST /activities
 * ---------------------------------------------------------------------- */
if ($path === '/activities' && ($method === 'GET' || $method === 'POST')) {
    $user = auth_user();

    if ($method === 'GET') {
        // G3 — m_activity has no owner column, so the owner is the producer.
        $mine = ($_GET['mine'] ?? 'true') !== 'false';
        if ($mine) {
            $stmt = db()->prepare('SELECT * FROM m_activity WHERE producer = ? ORDER BY id DESC');
            $fullname = (string) $user['fullname'];
            $stmt->bind_param('s', $fullname);
        } else {
            $stmt = db()->prepare('SELECT * FROM m_activity ORDER BY id DESC');
        }
        $rows = [];
        $result = stmt_result($stmt);
        while ($row = $result->fetch_assoc()) {
            $rows[] = $row;
        }
        $stmt->close();
        ok($rows);
    }

    $input = body();
    $producer = field($input, 'producer');
    $bd = field($input, 'business_development');
    $client = field($input, 'client_prospect_name');
    if ($bd === '' || $client === '') {
        fail('VALIDATION', 'business_development and client_prospect_name are required.');
    }
    if ($producer === '') {
        $producer = (string) $user['fullname'];
    }

    $type = field($input, 'type_of_business');
    if ($type !== '' && !in_array($type, ['Cross Selling', 'Direct', 'Bank', 'Agent'], true)) {
        fail('VALIDATION', 'type_of_business tidak valid.');
    }
    $status = field($input, 'status', 'Open');
    if (!in_array($status, ['Open', 'Bind', 'Loss'], true)) {
        $status = 'Open';
    }

    $effective = field($input, 'effective_date');
    $submit = field($input, 'submit_tsun');
    $effective = $effective === '' ? null : $effective;
    $submit = $submit === '' ? null : $submit;
    $curr = field($input, 'curr', 'IDR');
    $premium = number_or_null($input, 'estimated_premium');
    $percent = number_or_null($input, 'percent_brokerage');
    $brokerage = number_or_null($input, 'estimated_brokerage');
    $closing = number_or_null($input, 'closing_possibility');

    $stmt = db()->prepare(
        'INSERT INTO m_activity
           (producer, business_development, type_of_business, client_prospect_name,
            class_of_business, placement_handler, effective_date, curr,
            estimated_premium, percent_brokerage, estimated_brokerage,
            existing_insurer, existing_broker, closing_possibility, submit_tsun,
            proposal_status, status, remark, created_at)
         VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, NOW())'
    );
    $cob = field($input, 'class_of_business');
    $handler = field($input, 'placement_handler');
    $insurer = field($input, 'existing_insurer');
    $broker = field($input, 'existing_broker');
    $proposal = field($input, 'proposal_status');
    $remark = field($input, 'remark');

    $stmt->bind_param(
        'ssssssssdddssdssss',
        $producer,
        $bd,
        $type,
        $client,
        $cob,
        $handler,
        $effective,
        $curr,
        $premium,
        $percent,
        $brokerage,
        $insurer,
        $broker,
        $closing,
        $submit,
        $proposal,
        $status,
        $remark
    );
    if (!$stmt->execute()) {
        fail('SERVER', 'Activity gagal disimpan: ' . $stmt->error, 500);
    }
    $id = $stmt->insert_id;
    $stmt->close();
    ok(['id' => $id], ['id' => $id]);
}

/* -------------------------------------------------------------------------
 * GET|PUT /activities/{id}
 * ---------------------------------------------------------------------- */
if (preg_match('#^/activities/(\d+)$#', $path, $m)) {
    auth_user();
    $id = (int) $m[1];

    if ($method === 'GET') {
        $stmt = db()->prepare('SELECT * FROM m_activity WHERE id = ? LIMIT 1');
        $stmt->bind_param('i', $id);
        $row = stmt_result($stmt)->fetch_assoc();
        $stmt->close();
        if (!$row) {
            fail('NOT_FOUND', 'Activity tidak ditemukan.', 404);
        }
        ok($row);
    }

    if ($method === 'PUT') {
        $input = body();
        $existing = db()->prepare('SELECT id FROM m_activity WHERE id = ? LIMIT 1');
        $existing->bind_param('i', $id);
        if (!stmt_result($existing)->fetch_assoc()) {
            $existing->close();
            fail('NOT_FOUND', 'Activity tidak ditemukan.', 404);
        }
        $existing->close();

        $stmt = db()->prepare(
            'UPDATE m_activity SET
                producer = ?, business_development = ?, type_of_business = ?,
                client_prospect_name = ?, class_of_business = ?, placement_handler = ?,
                effective_date = ?, curr = ?, estimated_premium = ?,
                percent_brokerage = ?, estimated_brokerage = ?, existing_insurer = ?,
                existing_broker = ?, closing_possibility = ?, submit_tsun = ?,
                proposal_status = ?, status = ?, remark = ?
              WHERE id = ?'
        );
        $producer = field($input, 'producer');
        $bd = field($input, 'business_development');
        $type = field($input, 'type_of_business');
        $client = field($input, 'client_prospect_name');
        $cob = field($input, 'class_of_business');
        $handler = field($input, 'placement_handler');
        $effective = field($input, 'effective_date');
        $effective = $effective === '' ? null : $effective;
        $curr = field($input, 'curr', 'IDR');
        $premium = number_or_null($input, 'estimated_premium');
        $percent = number_or_null($input, 'percent_brokerage');
        $brokerage = number_or_null($input, 'estimated_brokerage');
        $insurer = field($input, 'existing_insurer');
        $broker = field($input, 'existing_broker');
        $closing = number_or_null($input, 'closing_possibility');
        $submit = field($input, 'submit_tsun');
        $submit = $submit === '' ? null : $submit;
        $proposal = field($input, 'proposal_status');
        $status = field($input, 'status', 'Open');
        $remark = field($input, 'remark');

        $stmt->bind_param(
            'ssssssssdddssdssssi',
            $producer,
            $bd,
            $type,
            $client,
            $cob,
            $handler,
            $effective,
            $curr,
            $premium,
            $percent,
            $brokerage,
            $insurer,
            $broker,
            $closing,
            $submit,
            $proposal,
            $status,
            $remark,
            $id
        );
        if (!$stmt->execute()) {
            fail('SERVER', 'Activity gagal diperbarui: ' . $stmt->error, 500);
        }
        $stmt->close();
        ok(null);
    }
}

/* -------------------------------------------------------------------------
 * GET /office/summary and GET /office/{module}
 * ---------------------------------------------------------------------- */
if ($method === 'GET' && $path === '/office/summary') {
    auth_user();
    ok($OFFICE_SUMMARY);
}

if (preg_match('#^/office/([a-z]+)$#', $path, $m)) {
    auth_user();
    foreach ($OFFICE_SUMMARY as $module) {
        if ($module['key'] === $m[1]) {
            ok($module);
        }
    }
    fail('NOT_FOUND', 'Modul tidak ditemukan.', 404);
}

/* -------------------------------------------------------------------------
 * POST /qr/verify — G1: endpoint intentionally not implemented
 * ---------------------------------------------------------------------- */
if ($method === 'POST' && $path === '/qr/verify') {
    auth_user();
    fail('NOT_FOUND', 'Verifikasi QR belum tersedia.', 404);
}

fail('NOT_FOUND', 'Endpoint tidak ditemukan: ' . $method . ' ' . $path, 404);
