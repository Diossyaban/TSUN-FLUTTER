<?php
/**
 * Talisman Employee Portal — thin JSON API (spec §6.2, option B).
 *
 * Hard rule (§7): this layer only READS/WRITES the existing `tsundb` tables.
 * It never creates a table, column, index or view.
 */

declare(strict_types=1);

date_default_timezone_set('Asia/Jakarta');

// Optional local overrides: api/config.local.php (never committed).
$local = [];
if (is_file(__DIR__ . '/config.local.php')) {
    /** @var array $local */
    $local = require __DIR__ . '/config.local.php';
}

function env_value(string $key, string $default = ''): string
{
    global $local;
    if (isset($local[$key])) {
        return (string) $local[$key];
    }
    $value = getenv($key);
    return ($value === false || $value === '') ? $default : $value;
}

function db(): mysqli
{
    static $conn = null;
    if ($conn instanceof mysqli) {
        return $conn;
    }

    mysqli_report(MYSQLI_REPORT_OFF);
    $conn = @new mysqli(
        env_value('TSUN_DB_HOST', '192.168.0.3'),
        env_value('TSUN_DB_USER', 'root'),
        env_value('TSUN_DB_PASS', ''),
        env_value('TSUN_DB_NAME', 'tsundb')
    );

    if ($conn->connect_errno) {
        fail('SERVER', 'Koneksi database gagal.', 500);
    }
    $conn->set_charset('utf8mb4');
    return $conn;
}

function json_out(array $payload, int $status = 200): void
{
    http_response_code($status);
    header('Content-Type: application/json; charset=utf-8');
    header('Cache-Control: no-store');
    echo json_encode($payload, JSON_UNESCAPED_UNICODE | JSON_UNESCAPED_SLASHES);
    exit;
}

function ok($data = null, array $extra = []): void
{
    json_out(array_merge(['success' => true, 'data' => $data], $extra));
}

function fail(string $code, string $message, int $status = 400, array $extra = []): void
{
    json_out(array_merge([
        'success' => false,
        'code'    => $code,
        'message' => $message,
    ], $extra), $status);
}

function body(): array
{
    $raw = file_get_contents('php://input');
    if ($raw === false || trim($raw) === '') {
        return $_POST;
    }
    $decoded = json_decode($raw, true);
    return is_array($decoded) ? $decoded : [];
}

/**
 * Executes a prepared statement and returns its result set.
 *
 * With `mysqli_report` off a failing query would otherwise return `false` and
 * blow up later with a fatal error, hiding the real problem behind an HTML 500.
 */
function stmt_result(mysqli_stmt $stmt): mysqli_result
{
    if (!$stmt->execute()) {
        fail('SERVER', 'Query gagal dijalankan: ' . $stmt->error, 500);
    }
    $result = $stmt->get_result();
    if (!$result instanceof mysqli_result) {
        fail('SERVER', 'Query tidak mengembalikan hasil.', 500);
    }
    return $result;
}

function field(array $src, string $key, string $default = ''): string
{
    $value = $src[$key] ?? $default;
    if (is_bool($value)) {
        return $value ? '1' : '0';
    }
    return is_scalar($value) ? trim((string) $value) : $default;
}

function number_or_null(array $src, string $key): ?float
{
    $value = $src[$key] ?? null;
    if ($value === null || $value === '') {
        return null;
    }
    return is_numeric($value) ? (float) $value : null;
}

/* -------------------------------------------------------------------------
 * Stateless bearer tokens (no token table — §7.3)
 * ---------------------------------------------------------------------- */

function app_secret(): string
{
    $secret = env_value('TSUN_TOKEN_SECRET', '');
    if ($secret === '') {
        // Fallback keeps a fresh deployment working; set TSUN_TOKEN_SECRET
        // in production so tokens cannot be forged.
        $secret = 'tsun-employee-' . env_value('TSUN_DB_PASS', 'local') . '-v1';
    }
    return $secret;
}

function token_issue(string $username, string $role): string
{
    $claims = [
        'u' => $username,
        'r' => $role,
        'e' => time() + 60 * 60 * 12, // 12 hours
    ];
    $payload = rtrim(strtr(base64_encode(json_encode($claims)), '+/', '-_'), '=');
    $signature = rtrim(strtr(base64_encode(hash_hmac('sha256', $payload, app_secret(), true)), '+/', '-_'), '=');
    return $payload . '.' . $signature;
}

function token_claims(): array
{
    $header = $_SERVER['HTTP_AUTHORIZATION'] ?? '';
    if ($header === '' && function_exists('apache_request_headers')) {
        $headers = apache_request_headers();
        $header = $headers['Authorization'] ?? $headers['authorization'] ?? '';
    }
    if (!preg_match('/^Bearer\s+(.+)$/i', trim($header), $m)) {
        fail('AUTH_INVALID', 'Token tidak ditemukan.', 401);
    }
    $parts = explode('.', $m[1]);
    if (count($parts) !== 2) {
        fail('AUTH_INVALID', 'Token tidak valid.', 401);
    }
    [$payload, $signature] = $parts;

    $expected = rtrim(strtr(base64_encode(hash_hmac('sha256', $payload, app_secret(), true)), '+/', '-_'), '=');
    if (!hash_equals($expected, $signature)) {
        fail('AUTH_INVALID', 'Token tidak valid.', 401);
    }
    $claims = json_decode(base64_decode(strtr($payload, '-_', '+/')) ?: '', true);
    if (!is_array($claims) || empty($claims['u'])) {
        fail('AUTH_INVALID', 'Token tidak valid.', 401);
    }
    if (($claims['e'] ?? 0) < time()) {
        fail('AUTH_EXPIRED', 'Sesi berakhir, silakan login kembali.', 401);
    }
    return $claims;
}

function auth_user(): array
{
    static $cached = null;
    if (is_array($cached)) {
        return $cached;
    }
    $claims = token_claims();
    $stmt = db()->prepare(
        'SELECT id, username, fullname, email, m_employee_id, roleid
           FROM m_login WHERE username = ? LIMIT 1'
    );
    $username = (string) $claims['u'];
    $stmt->bind_param('s', $username);
    $row = stmt_result($stmt)->fetch_assoc();
    $stmt->close();
    if (!$row) {
        fail('AUTH_EXPIRED', 'Akun tidak aktif.', 401);
    }
    $cached = $row;
    return $row;
}

/* -------------------------------------------------------------------------
 * Helpers
 * ---------------------------------------------------------------------- */

function geo_distance(float $lat1, float $lng1, float $lat2, float $lng2): float
{
    $r = 6371000.0;
    $dLat = deg2rad($lat2 - $lat1);
    $dLng = deg2rad($lng2 - $lng1);
    $a = sin($dLat / 2) ** 2
        + cos(deg2rad($lat1)) * cos(deg2rad($lat2)) * sin($dLng / 2) ** 2;
    return $r * 2 * atan2(sqrt($a), sqrt(1 - $a));
}

function iso_week(string $date): int
{
    $dt = new DateTimeImmutable($date);
    return (int) $dt->format('W');
}

/**
 * Stores a data-URL JPEG/PNG inside uploads/ and returns the relative path.
 * Keeps the 4 MB ceiling from risk R5.
 */
function store_photo(string $dataUrl): string
{
    if (!preg_match('#^data:image/(\w+);base64,#', $dataUrl, $m)) {
        fail('PHOTO_INVALID', 'Format foto tidak valid.');
    }
    $extension = strtolower($m[1]);
    if (!in_array($extension, ['jpeg', 'jpg', 'png'], true)) {
        fail('PHOTO_INVALID', 'Format foto tidak didukung.');
    }
    $binary = base64_decode(substr($dataUrl, strpos($dataUrl, ',') + 1), true);
    if ($binary === false) {
        fail('PHOTO_INVALID', 'Data foto rusak.');
    }
    if (strlen($binary) > 4 * 1024 * 1024) {
        fail('PHOTO_INVALID', 'Ukuran foto melebihi 4 MB.');
    }
    $dir = __DIR__ . '/uploads';
    if (!is_dir($dir) && !mkdir($dir, 0755, true) && !is_dir($dir)) {
        fail('SERVER', 'Folder uploads tidak dapat dibuat.', 500);
    }
    $name = 'absen_' . date('Ymd_His') . '_' . bin2hex(random_bytes(4)) . '.' . $extension;
    if (file_put_contents($dir . '/' . $name, $binary) === false) {
        fail('SERVER', 'Foto gagal disimpan.', 500);
    }
    return 'uploads/' . $name;
}

function user_payload(array $row): array
{
    $division = null;
    $stmt = db()->prepare(
        'SELECT m.m_division_name
           FROM m_login l
           INNER JOIN m_mapping_disposition t ON t.by_employee_username = l.username
           INNER JOIN m_division m ON m.m_division_id = t.m_division_id
          WHERE l.username = ? LIMIT 1'
    );
    if ($stmt) {
        $username = (string) $row['username'];
        $stmt->bind_param('s', $username);
        $divisionRow = stmt_result($stmt)->fetch_assoc();
        $stmt->close();
        $division = $divisionRow['m_division_name'] ?? null;
    }

    return [
        'username'   => (string) $row['username'],
        'fullname'   => (string) $row['fullname'],
        'email'      => (string) $row['email'],
        'employeeId' => $row['m_employee_id'] !== null ? (string) $row['m_employee_id'] : null,
        'division'   => $division,
        'roleId'     => isset($row['roleid']) ? (int) $row['roleid'] : null,
    ];
}
