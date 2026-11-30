# SPESIFIKASI REBUILD — TALISMAN EMPLOYEE PORTAL (`tsun-employee-main`) → FLUTTER

> **Status dokumen:** v1.0 — disusun dari pembacaan langsung seluruh source PHP di folder ini (bukan dari desain ideal).
> **Tujuan:** programmer Flutter (manusia atau AI agent) dapat membangun ulang aplikasi ini **tampilan 1:1** dan **fungsi setara**, tanpa perlu membuka file PHP lagi.
> **Basis verifikasi:** `camera_qr.php`, `dashboard.php`, `bottom-nav.html`, `header.php`, `absen.php`, `absen_marketing.php`, `absen_history.php`, `activity.php`, `add_activity.php`, `edit_activity.php`, `menu_marketing.php`, `profile.php`, `location.php`, `t-office.php`, `office_detail.php`, `chart.php`, `login.php`, `login.html`, `index.html`, `submit_absen.php`, `submit_absen_marketing.php`, `download_absen.php`, `auth.php`, `register.php`, `db.php`.
> **Aturan utama:** jangan mengarang fitur. Bagian yang di source PHP **tidak ada** (mis. verifikasi QR, insert activity) diberi label `GAP` dan harus diputuskan sebelum dikoding.

---

## 0. Ringkasan Eksekutif

| Aspek | Nilai |
|---|---|
| Jenis aplikasi | Employee mobile portal (absensi, QR, marketing activity, profil, lokasi, T-Office) |
| Platform asal | PHP 8 + MySQL `tsundb` + HTML/CSS/JS vanilla, dijalankan di mobile browser |
| Target baru | Flutter 3.24+ (Android/iOS), Material 3 dimatikan secara visual (custom glass theme) |
| Bahasa UI | Inggris + beberapa label Indonesia (`Absen`, `Lokasi`, `Profil`, `Riwayat Absen`, `Minggu ke-`) |
| Font | **Figtree** (Google Fonts, variable 300–900; aplikasi memakai 300/400/500/600/700/800) |
| Warna brand | **#2F2131** (plum) di atas **#FFFFFF** murni, tanpa aksen emas |
| Gaya visual | iOS “liquid glass”: kartu putih transparan, blur 20–30px, border putih 1px, shadow plum lembut, sudut 18–34px |
| Jumlah layar | 14 layar + 1 splash; 3 halaman legacy yang harus dinormalisasi |
| Akses data | **Langsung ke MySQL `tsundb` via `mysqli` (`db.php`)**. Tidak ada layer API/REST. `index.html` tidak menyentuh DB maupun API. |
| Tabel database | **Hanya tabel existing. Tidak membuat tabel, kolom, atau index baru** (lihat §7). |
| Backend | PHP + MySQL existing (opsi A) atau endpoint JSON tipis di atas tabel yang sama (opsi B) |
| Estimasi token menjalankan dokumen ini | **± 715.000 token** untuk paritas penuh (lihat §12) |

---

## 1. Cara Memakai Dokumen Ini

1. Baca §2–§4 untuk memahami cakupan dan sistem visual.
2. Kerjakan **Phase 0 → Phase 9** (§10) berurutan. Jangan lompat ke layar sebelum design system (Phase 1) selesai.
3. Setiap phase punya **Definition of Done** yang bisa diuji. Berhenti dan verifikasi sebelum lanjut.
4. Gunakan prompt siap-tempel di §11.
5. Semua angka CSS di dokumen ini adalah **logical pixel** (`1rem = 16px`, `1 CSS px = 1 dp`), jadi bisa dipakai langsung di Flutter.

---

## 2. Inventaris Source & Peta Fitur

### 2.1 Tabel file → layar → status

| File PHP | Route baru Flutter | Fungsi | Status di source | Catatan untuk Flutter |
|---|---|---|---|---|
| `index.html` | `/splash` | Splash 2,5 detik + progress bar 2,3 detik | Ada | **Murni HTML/CSS**; tanpa PHP, DB, atau API; autoredirect ke `login.php` |
| `login.html` | `/login` | Desain login (form POST ke `login.php`) | Ada | Pakai desain ini, bukan `login.php` |
| `login.php` | — | Proses login + desain cadangan | Ada | Jadikan endpoint JSON tipis di atas tabel `m_login` existing |
| `auth.php` | `POST /api/auth/login` | Login JSON untuk kemungkinan mobile | Ada | Basis kontrak API |
| `register.php` | — | Registrasi tanpa UI | Ada | Tidak dipakai; sembunyikan |
| `dashboard.php` | `/dashboard` | Header user, banner, Executive Menu (SP), Global Networks, sosial, Copilot orb, loading overlay | Ada | Layar paling kompleks |
| `header.php` | komponen `UserGlassHeader` | Bar user + logout + deteksi offline | Ada | Warna biru `#014cbd` di-override CSS dashboard → **pakai versi plum glass** |
| `bottom-nav.html` | komponen `GlassBottomNav` | 5 item + FAB QR tengah | Ada | Fixed, tinggi 78 |
| `camera_qr.php` | `/scan` | Scanner QR (`html5-qrcode`, kamera belakang, `fps:10`, `qrbox:250`) | Ada | **Tidak ada** verifikasi QR (GAP) |
| `absen.php` | `/attendance` | Selfie + GPS + geofence 100 m + kirim absen | Ada | Status “Masuk” |
| `absen_marketing.php` | `/attendance/marketing` | Selfie + input jam + GPS + kirim | Ada | **Masih tema biru lama** → normalisasi |
| `submit_absen.php` | `POST /api/attendance` | Simpan foto base64 + baris `absen_log` | Ada | Validasi minim |
| `submit_absen_marketing.php` | `POST /api/attendance/marketing` | Sama, waktu = tanggal hari ini + `HH:MM` | Ada | Kirim `created_at` juga |
| `absen_history.php` | `/attendance/history` | Riwayat bulan berjalan, dikelompokkan per minggu ISO | Ada | + tombol CSV |
| `download_absen.php` | `GET /api/attendance/export` | CSV bulan berjalan | Ada | Stream CSV |
| `menu_marketing.php` | `/marketing` | Grid 6 menu e-Marketing | Ada | 3 link tujuan tidak ada (GAP) |
| `activity.php` | `/marketing/activities` | Daftar aktivitas + total + edit | Ada | Menampilkan **semua** user (bug) |
| `add_activity.php` | `/marketing/activities/new` | Form 18 field | **Tidak menyimpan apa pun** (GAP) | Harus dibuat insert-nya |
| `edit_activity.php` | `/marketing/activities/:id/edit` | Update aktivitas | Ada | Tema biru lama → normalisasi |
| `profile.php` | `/profile` | Profil + Approval Hierarchy | Ada | Query 4 tabel |
| `location.php` | `/location` | Peta Leaflet + koordinat GPS | Ada | OSM tiles |
| `t-office.php` | `/office` | 5 board: e-Letter, e-Form, e-Booking, e-Delivery, e-Library | Ada (data statis) | Count & item hardcoded |
| `office_detail.php` | `/office/:module` | Halaman detail kosong | Placeholder | Buat list nyata atau kosongkan rapi |
| `chart.php` | — | Contoh Chart.js, bukan data nyata | Demo | Jangan direplikasi |
| `default.php`, `index1.html` | — | Tidak dipakai | Dead code | Jangan direplikasi |

### 2.2 GAP fungsional yang wajib diputuskan

| # | GAP | Bukti | Keputusan yang disarankan |
|---|---|---|---|
| G1 | QR hanya menampilkan teks, tidak memverifikasi/menyimpan | `camera_qr.php` → `onScanSuccess` hanya `innerHTML` + `stop()`; `verify_qr.php` masih komentar | Buat `POST /api/qr/verify`; sampai siap, tampilkan hasil + tombol “Gunakan” nonaktif |
| G2 | “Add Activity” tidak melakukan insert | `add_activity.php` tidak punya blok `POST`/`INSERT` | Implementasi `POST /api/activities` |
| G3 | Daftar aktivitas tidak difilter user | `activity.php`: `SELECT * FROM m_activity` | Filter by `email`/`username` |
| G4 | 3 link marketing 404 | `content_management.php`, `analytics.php`, `budgeting.php` tidak ada | Sembunyikan atau beri empty-state “Coming soon” |
| G5 | `chart.php` data fiktif | `$32,575`, `17,430` | Tidak diporting |
| G6 | Password plaintext | `login.php` membandingkan `password = ?` langsung | Ganti isi kolom `password` existing dengan `password_hash`/bcrypt — tanpa ALTER |
| G7 | Kredensial DB hardcoded | `db.php`: host `192.168.0.3`, user `root` | Pindah ke env var |
| G8 | Menu dari SP bisa menunjuk halaman tak ada | `sp_get_user_menus_by_email` | Route resolver + fallback “Menu belum tersedia” |
| G9 | `absen.php` menyertakan bottom-nav **sebelum** `<!DOCTYPE>` | baris 10 | Tidak relevan di Flutter; catat saja |
| G10 | Baris JS mati di `absen.php` | `-6.227319487044703, 106.80486447884789` | Jangan diporting |

---

### 2.3 Jalur data aktual — DB langsung, bukan API

**Jawaban singkat: `index.html` tidak berisi database maupun API.** File itu 334 baris HTML + CSS murni (font Google + gradient), lalu:

```html
<script>
  setTimeout(function(){
    window.location.href='login.php';
  },2500);
</script>
```

Tidak ada `fetch`, `XMLHttpRequest`, `mysqli`, `PDO`, atau URL API di dalamnya.

**Seluruh aplikasi memakai koneksi database langsung:**

| Bukti | Isi |
|---|---|
| `db.php` | `new mysqli("192.168.0.3", "root", "…", "tsundb")` — satu koneksi global, di-`require` tiap halaman |
| `login.php` / `auth.php` | `SELECT * FROM m_login WHERE email=? AND password=?` langsung; `auth.php` hanya membungkus hasilnya sebagai JSON, bukan service terpisah |
| `dashboard.php` | `CALL sp_get_user_menus_by_email(?)` langsung |
| `profile.php` | JOIN 4 tabel langsung |
| `activity.php` / `edit_activity.php` | `SELECT`/`UPDATE m_activity` langsung |
| `submit_absen*.php` | `INSERT INTO absen_log` langsung |
| `absen_history.php` / `download_absen.php` | `SELECT ... FROM absen_log` langsung |
| Satu-satunya `fetch()` | ke file PHP (`submit_absen.php`, `submit_absen_marketing.php`) — bukan ke API eksternal |

**Konsekuensi untuk Flutter:**

1. Tidak ada kontrak API untuk diikuti; Flutter butuh jembatan.
2. Opsi A: `dio` + cookie jar, login lewat endpoint JSON tipis (karena `login.php` mengembalikan HTML + redirect).
3. Opsi B: endpoint JSON tipis (`/api/...`) yang **tetap membaca/menulis tabel yang sama** — bukan backend dengan skema baru.
4. **Tidak ada tabel baru.** Jangan menambah tabel untuk token, QR, session, atau log. Gunakan `$_SESSION`/cookie (opsi A), atau simpan state di file/kolom yang sudah ada (opsi B). Bila benar-benar butuh skema, ajukan dulu ke user.

---

## 3. Design System (WAJIB 1:1)

### 3.1 Palet warna

| Token | Nilai | Pemakaian |
|---|---|---|
| `plum` | `#2F2131` | Semua teks utama, ikon header, tombol primer, gradient, shadow |
| `bg` | `#FFFFFF` | Latar dasar seluruh halaman |
| `textSecondary` | `#726B74` | Subtitle, email profil |
| `textMuted` | `#777777` | Label kecil (`SCAN RESULT`, `GPS Coordinates`) |
| `textSoft` | `#8A848E` | Footer, versi |
| `glassTop` | `rgba(255,255,255,0.58)` | Awal gradient kartu kaca |
| `glassBottom` | `rgba(255,255,255,0.18)` | Akhir gradient kartu kaca |
| `glassSoft` | `rgba(255,255,255,0.42)` | Section sosial, banner wrapper |
| `borderStrong` | `rgba(255,255,255,0.90)` | Border kartu utama |
| `borderSoft` | `rgba(255,255,255,0.76)` | Border kartu sekunder |
| `hairline` | `rgba(47,33,49,0.08)` | Garis pemisah `detail-row`, `task-row` |
| `chipFill` | `rgba(47,33,49,0.15)` | Badge/pill level, status |
| `navTop` | `rgba(47,33,49,0.64)` | Gradient bottom nav |
| `navBottom` | `rgba(47,33,49,0.46)` | Gradient bottom nav |
| `headerTop` | `rgba(47,33,49,0.62)` | Gradient header sticky |
| `headerBottom` | `rgba(47,33,49,0.44)` | Gradient header sticky |

Catatan: `#D4A359`, `#B8863B`, `#E0B772`, `#FAF8F5`, `#2A1F2D`, `#37263D` **tidak boleh muncul** di aplikasi baru.

### 3.2 Latar halaman (persis seperti CSS)

CSS asli:

```css
background-color: #FFFFFF;
background-image:
  radial-gradient(circle at 86% 5%,  rgba(47,33,49,0.22), transparent 38%),
  radial-gradient(circle at 14% 16%, rgba(47,33,49,0.14), transparent 36%),
  radial-gradient(circle at 18% 58%, rgba(47,33,49,0.14), transparent 44%),
  radial-gradient(circle at 82% 88%, rgba(47,33,49,0.24), transparent 42%),
  linear-gradient(165deg, #FFFFFF 0%, #FFFFFF 55%, #FFFFFF 100%);
background-attachment: fixed;
```

Implementasi Flutter yang benar (bukan `RadialGradient` bertumpuk, karena radius CSS relatif ke *farthest-corner*):

```dart
// lib/core/widgets/app_background.dart
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

class AppBackground extends StatelessWidget {
  const AppBackground({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        const Positioned.fill(child: ColoredBox(color: Color(0xFFFFFFFF))),
        Positioned.fill(
          child: IgnorePointer(
            child: CustomPaint(painter: _CssRadialBackgroundPainter()),
          ),
        ),
        Positioned(
          top: -40, left: 60,
          child: _BlurOrb(size: 260, color: const Color(0x422F2131), blur: 44),
        ),
        Positioned(
          bottom: -50, right: 48,
          child: _BlurOrb(size: 300, color: const Color(0x472F2131), blur: 44),
        ),
        Positioned.fill(child: child),
      ],
    );
  }
}

class _CssRadialBackgroundPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;

    void radial(Alignment align, double alpha, double stop) {
      final center = align.alongSize(size);
      final farthest = <Offset>[
        Offset.zero,
        Offset(size.width, 0),
        Offset(0, size.height),
        Offset(size.width, size.height),
      ].map((p) => (p - center).distance).reduce((a, b) => a > b ? a : b);

      final paint = Paint()
        ..shader = ui.Gradient.radial(
          center,
          farthest * stop,
          [const Color(0xFF2F2131).withValues(alpha: alpha),
           const Color(0xFF2F2131).withValues(alpha: 0)],
          [0.0, 1.0],
        );
      canvas.drawRect(rect, paint);
    }

    radial(const Alignment(0.72, -0.90), 0.22, 0.38);
    radial(const Alignment(-0.72, -0.68), 0.14, 0.36);
    radial(const Alignment(-0.64, 0.16), 0.14, 0.44);
    radial(const Alignment(0.64, 0.76), 0.24, 0.42);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _BlurOrb extends StatelessWidget {
  const _BlurOrb({required this.size, required this.color, required this.blur});
  final double size;
  final Color color;
  final double blur;

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ui.ImageFilter.blur(sigmaX: blur, sigmaY: blur),
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(shape: BoxShape.circle, color: color),
      ),
    );
  }
}
```

Catatan `sigma`: CSS `blur(Npx)` dan `ImageFilter.blur(sigmaX: N)` sama-sama memakai **standard deviation**, jadi mulai dari angka yang sama (orb 44, kartu 20–24, nav 26). Jika terasa berat di perangkat low-end, turunkan sigma 30–50% lalu verifikasi ulang lewat golden test.

### 3.3 Tipografi — “model font” Figtree

**Identitas font**

| Properti | Nilai |
|---|---|
| Family | **Figtree** |
| Klasifikasi | Geometric sans-serif, humanis, x-height tinggi, aperture terbuka, terminal agak membulat; sangat mirip “Inter/Poppins tetapi lebih hangat” |
| Variable axis | `wght 300–900` |
| Weight yang dipakai | 300 (Light), 400 (Regular), 500 (Medium), 600 (SemiBold), 700 (Bold), 800 (ExtraBold) |
| Italic | Tidak dipakai |
| Lisensi | SIL Open Font License 1.1 (aman dibundel di aplikasi komersial) |
| Ketersediaan | `https://fonts.google.com/specimen/Figtree`; repo `google/fonts` → `ofl/figtree/` |
| Fallback CSS | `system-ui, -apple-system, "Segoe UI", Roboto, Arial, sans-serif` |
| Karakter angka | Tabular secara default tidak aktif; nominal (`number_format`) tidak butuh tabular |

**Cara memasang (rekomendasi: bundel, jangan runtime-fetch)**

```yaml
# pubspec.yaml
flutter:
  fonts:
    - family: Figtree
      fonts:
        - asset: assets/fonts/Figtree-Light.ttf      # 300
        - asset: assets/fonts/Figtree-Regular.ttf    # 400
        - asset: assets/fonts/Figtree-Medium.ttf     # 500
        - asset: assets/fonts/Figtree-SemiBold.ttf   # 600
        - asset: assets/fonts/Figtree-Bold.ttf       # 700
          weight: 700
        - asset: assets/fonts/Figtree-ExtraBold.ttf  # 800
          weight: 800
```

Alternatif cepat: `google_fonts: ^6.2.1` + `GoogleFonts.figtreeTextTheme()`. **Jangan** pakai runtime fetch untuk produksi karena aplikasi ini butuh tampilan identik saat offline.

**Skala tipografi (CSS → Flutter)**

| Peran | CSS asal | px | Weight | Warna | Extra | Pemakaian |
|---|---|---|---|---|---|---|
| Splash/Login judul | `3rem` | 48 | 700 | plum | — | `Talisman` |
| Page title | `2rem` | 32 | 800 | plum | — | `QR Scanner`, `My Profile`, `e-Marketing` |
| Page title riwayat | `42px` | 42 | 700 | plum | center | `Riwayat Absen…` |
| Page title T-Office | `48px` | 48 | 800 | plum | center | `T-Office` |
| Section heading | `1.52rem` | 24.3 | 700 | plum | garis 1px setelah teks | `Executive Menu` |
| Card title | `1.15rem` | 18.4 | 700 | plum | — | `Marketing Applications` |
| Riwayat minggu | `30px` | 30 | 700 | plum | border-bottom | `Minggu ke-48` |
| Judul aktivitas | `1.15rem` | 18.4 | 700 | plum | — | nama prospek |
| Body default | `16px` | 16 | 400 | plum | line-height ±1.5 | teks umum |
| Body kecil | `.9rem` | 14.4 | 400 | `#726B74` | — | tipe bisnis, email manajer |
| Subtitle | `.95rem` / `1rem` | 15–16 | 400 | `#726B74` | — | `Scan Attendance QR Code` |
| Label kecil | `12px` | 12 | 400/700 | `#777` | uppercase, letter-spacing .5 | `SCAN RESULT`, `EMPLOYEE ID` |
| Nav label | `11px` | 11 | 600 | putih .88 | — | Home/Absen/Lokasi/Profil |
| Nav label mobile | `10px` | 10 | 600 | putih .88 | ≤480px | — |
| Tombol | `14px` | 14 | 700 | putih/plum | — | Rescan/Back/Save |
| Tombol login | `15px` | 15 | 700 | putih | — | Login |
| Badge | `11–12px` | 11–12 | 700 | `#2F2131` | pill | status, level, brokerage |
| Menu label | `.76rem` | 12.2 | 600 | plum | line-height 1.32 | grid Executive Menu |
| Network title | `.85rem` | 13.6 | 700 | plum | — | Aesis, GBN, WBN |
| Network rating | `.74rem` | 11.8 | 600 | plum | pill | bintang |

`ThemeData`:

```dart
// lib/core/theme/app_theme.dart
ThemeData buildAppTheme() {
  const plum = Color(0xFF2F2131);
  final base = ThemeData(useMaterial3: false, brightness: Brightness.light);
  final t = base.textTheme.apply(
    fontFamily: 'Figtree',
    bodyColor: plum,
    displayColor: plum,
  );

  return base.copyWith(
    scaffoldBackgroundColor: const Color(0xFFFFFFFF),
    splashFactory: InkSparkle.splashFactory,
    colorScheme: const ColorScheme.light(
      primary: plum,
      onPrimary: Colors.white,
      secondary: plum,
      surface: Colors.white,
      onSurface: plum,
    ),
    textTheme: t.copyWith(
      displayLarge: t.displayLarge!.copyWith(fontSize: 48, fontWeight: FontWeight.w700, height: 1.15),
      headlineLarge: t.headlineLarge!.copyWith(fontSize: 32, fontWeight: FontWeight.w800, height: 1.2),
      headlineSmall: t.headlineSmall!.copyWith(fontSize: 24, fontWeight: FontWeight.w700),
      titleLarge: t.titleLarge!.copyWith(fontSize: 18.4, fontWeight: FontWeight.w700),
      bodyLarge: t.bodyLarge!.copyWith(fontSize: 16, height: 1.5),
      bodyMedium: t.bodyMedium!.copyWith(fontSize: 14.4, height: 1.5),
      labelSmall: t.labelSmall!.copyWith(fontSize: 12, letterSpacing: 0.5, color: const Color(0xFF777777)),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: const Color(0xCCFFFFFF),
      hintStyle: const TextStyle(color: Color(0xFF847E88)),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0x142F2131), width: 1),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: Color(0x1A2F2131), width: 1),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(18),
        borderSide: const BorderSide(color: plum, width: 1.2),
      ),
    ),
  );
}
```

### 3.4 Radius, shadow, blur, spacing, motion

| Token | Nilai CSS | Flutter |
|---|---|---|
| Radius kartu utama | 30–32px | `BorderRadius.circular(30..32)` |
| Radius kartu sekunder | 24–28px | 24–28 |
| Radius input/tombol | 18–22px | 18–22 |
| Radius pil | 999px | `StadiumBorder()` |
| Radius kartu jaringan | 1.25rem | 20 |
| Radius ikon menu | 1.3rem | 20.8 |
| Bottom nav radius | 34px | 34 |
| Shadow kartu | `0 25px 50px rgba(47,33,49,.12)` | `BoxShadow(color: Color(0x1F2F2131), blurRadius: 50, offset: Offset(0,25))` |
| Shadow kartu medium | `0 18px 40px -10px rgba(47,33,49,.11)` | `blurRadius: 40, spreadRadius: -10, offset: (0,18)` |
| Shadow nav | `0 20px 44px -6px rgba(47,33,49,.36)` | `blurRadius: 44, spreadRadius: -6, offset: (0,20)` |
| Shadow FAB | `0 12px 26px rgba(47,33,49,.45)` | `blurRadius: 26, offset: (0,12)` |
| Blur kartu | `blur(10–24px) saturate(180–220%)` | `ImageFilter.blur(sigma: 10–24)` + `ColorFiltered` saturasi |
| Blur nav/header | `blur(26px) saturate(230%)` | `sigma: 26` + saturasi 1.3 |
| Spasi skala | 4, 6, 8, 10, 12, 14, 16, 18, 20, 24, 28, 32 | `AppSpacing` |
| Padding halaman | 20px, bawah 120px (karena bottom nav) | `EdgeInsets.fromLTRB(20,20,20,120)` |
| Motion hover | `translateY(-4px)`, 0.24s `cubic-bezier(.22,1,.36,1)` | `AnimatedContainer`/`Transform.translate` + `Curves.easeOutQuint` |
| Motion tap | `scale(.94)` | `AnimatedScale` |
| Spinner | 46×46, border 3, 0.9s linear | `CircularProgressIndicator` custom / `RotationTransition` |
| Overlay fade | 0.35s | `AnimatedOpacity` |

**Penting:** CSS `inset 0 1px 1px rgba(255,255,255,.9)` **tidak bisa** dibuat dengan `BoxShadow` Flutter (tidak ada inset). Simulasikan dengan garis gradien putih 1px di tepi atas di dalam `ClipRRect`:

```dart
Positioned.fill(
  child: IgnorePointer(
    child: DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Colors.white.withValues(alpha: 0.9), Colors.transparent],
          stops: const [0.0, 0.06],
        ),
      ),
    ),
  ),
)
```

### 3.5 Komponen atom

| Komponen | Spesifikasi |
|---|---|
| `GlassCard` | radius 30–32, padding 24, gradient 145° white .58→.18, border white .90, blur sigma 22, shadow lembut |
| `PageHeader` | Row: kiri `title` 32/800 + `subtitle` 16 `#726B74`; kanan kotak 58×58 radius 18, gradient plum .95→.82, border putih 2, ikon putih 22 |
| `PrimaryButton` | tinggi 52–58, radius 18–22, gradient plum .95→.82, border putih 2, teks putih 14–15/700, shadow `0 12px 26px rgba(47,33,49,.16–.30)` |
| `SecondaryButton` | tinggi 52, radius 18, fill white .55, border white .90, teks plum 14/700 |
| `PillBadge` | padding 4–5 vertikal / 10–12 horizontal, radius 999, fill plum .15, teks plum 11–12/700 |
| `SectionHeading` | 24.3/700 + garis horizontal 1px `linear-gradient(90deg, rgba(47,33,49,.28), transparent)` selebar sisa ruang, margin-left 14 |
| `IconPedestal` (menu) | 64×64, radius 20.8, gradient plum .16→white .42→plum .12, border plum .16 (atas putih), gambar 44×44, drop-shadow plum .24 |
| `InputGlass` | tinggi 52–58, radius 16–20, fill white .25–.80, ikon kiri 18px pada x=16–18, fokus: border plum + ring `0 0 0 4px rgba(47,33,49,.12)` |
| `Spinner` | 46×46, border 3–4 plum .14, top plum, 0.9s linear |
| `EmptyState` | kartu kaca radius 28–30, padding 40/20, teks tengah |

---

## 4. Spesifikasi Layar

> Semua layar memakai `AppBackground` + `SafeArea` + scroll. Padding horizontal 20 (kecuali dashboard 16), padding bawah minimal 120 bila ada bottom nav.

### 4.1 Splash — `/splash` (dari `index.html`)

**Layout (tengah, kartu max 440):**
- Kartu kaca radius 38, padding 45×30, gradient white .55→.15, blur 30, shadow plum .12.
- Logo 84×84 radius 18, background putih, border plum .55 2px, padding gambar 6, `logo-mark.png`.
- Judul `Talisman` 48/700 plum.
- Subtitle 2 baris: `PT. Talisman Insurance Brokers` + `Employee Mobile Portal`, 16 `#736D77`, line-height 1.6.
- Progress track tinggi 10, radius 999, fill plum .08; fill gradient `#2F2131 → #6B5570`, animasi 2,3 detik ke 100%.
- Teks `Preparing workspace...` 13 `#7E7882`, margin-top 14.
- Footer `© 2026 PT. Talisman Insurance Brokers` 12 `#8B8590` + `Version 1.0`.
- Dua orb blur 80px di kiri-atas dan kanan-bawah.

**State:** setelah 2.500 ms → `context.go('/login')` (jika token ada → `/dashboard`).
**Acceptance:** progress bar selesai tepat sebelum pindah layar; tidak ada flash putih.

---

### 4.2 Login — `/login` (desain `login.html`, proses `login.php`)

**Layout (kartu max 450, padding 40/30/30, radius 38):**
- Logo 84×84 (sama seperti splash).
- Judul 48/700, subtitle 2 baris 16 `#6E6872` line-height 1.7.
- Input email: tinggi 58, radius 20, fill white .25, border white .85, ikon `fa-envelope` di kiri (x=18, abu `#857D8B`), placeholder `Email`.
- Input password: sama, ikon `fa-lock`, placeholder `Password`, `obscureText: true`, ada tombol mata opsional.
- Tombol `Login`: tinggi 58, radius 22, gradient plum .95→.82, border putih 2, ikon `fa-right-to-bracket` + teks 15/700.
- Footer `PT. Talisman Insurance Brokers` + `Version 1.0` 12 `#7B7382`.
- Orb 420×420 blur 90 di dua sudut (versi login lebih besar dari splash).

**Perilaku:** validasi email format + password non-kosong; loading state pada tombol; error → dialog/dialogSheet dengan judul `Login Failed`, teks `Invalid email or password.`, tombol plum. Sukses → simpan token/session → `/dashboard`.

**Acceptance:** tidak ada keyboard overflow; tombol naik saat keyboard muncul; error tampil tanpa crash.

---

### 4.3 Dashboard — `/dashboard` (dari `dashboard.php`)

**Struktur:**
```text
[LoadingOverlay saat pertama]
[UserGlassHeader sticky: avatar 32 | nama 12/700 | Logout pill]
[OfflineBanner (muncul saat offline)]
[ScrollView padding 16, bawah 118]
  ├─ BannerWrapper radius 22.4 padding 6 → gambar TeAM radius 16.8
  ├─ GlassCard "Executive Menu" radius 24.8 padding 20/17.6
  │    └─ Grid minmax(92) gap 19.2/12 → item (IconPedestal 64 + label 12.2/600)
  ├─ "Our Global Networks" + slider horizontal 152px per kartu
  ├─ "Connect with Us" kartu sosial 3 tombol 46×46
[CopilotOrb 74px draggable, kanan bawah 18/102]
[GlassBottomNav]
```

**Angka kunci:**
- Container max-width 680, padding `.95rem 1rem 1.5rem`.
- Section heading 24.3/700 + garis, margin-bottom 16.
- Banner: wrapper fill white .42, border white .72, padding 6, radius 22.4, shadow 36/-10.
- Grid menu: `minmax(92px, 1fr)`, gap 19.2 vertikal / 12 horizontal. Mobile ≤420 → **3 kolom tetap**.
- Item menu: padding 8/4, radius 18.4; hover naik 4, tap scale .94.
- Icon pedestal 64, gambar 44, label margin-top 8.8, line-height 1.32.
- Network slider: `ListView(scrollDirection: horizontal)`, kartu lebar 152, padding 12/10, radius 20, logo box tinggi 44 putih .90 radius 12, logo max-height 28; judul 13.6/700; rating pill.
- Sosial: kartu radius 21.6 padding 20/16; tombol 46 radius 14 fill white .62 border white .88; ikon 28.
- Copilot: 74 lingkaran, gradient plum .64→.20, border putih .45, blur, gambar 32, teks `Copilot` 10.5/600 putih; bisa digeser; tap (tanpa drag) → buka `https://short.talisman.co.id/TeRA`.
- Loading overlay: full screen putih + spinner, hilang setelah frame pertama (`addPostFrameCallback`).

**Header user (menggantikan `header.php`):**
- Sticky, gradient `rgba(47,33,49,.62) → .44`, blur sigma 26, border-bottom putih .38, tinggi ±56, padding 8/16.
- Avatar bulat 32 putih border, nama 12/700 putih, tombol `Logout` pill putih .82 teks plum 12/700.

**Data:** `GET /api/menus`; bila gagal gunakan daftar fallback (6 menu) dan tampilkan toast halus.
**Offline:** banner plum `.92`, teks putih 12–13/700, `🔌 Tidak ada koneksi internet. Periksa jaringan Anda.`
**Acceptance:** grid tidak overflow pada 320px; slider snap; copilot tidak menutupi FAB; header tidak menghalangi konten saat scroll.

---

### 4.4 QR Scanner — `/scan` (dari `camera_qr.php`)

**Layout:**
- Padding 20, bawah 120.
- `PageHeader`: judul `QR Scanner` 32/800; subtitle `Scan Attendance QR Code` 16 `#726B74`; ikon kanan kotak 58 radius 18 gradient plum .92→.82, ikon `fa-qrcode` putih 24, border putih 2. Margin-bottom 22.
- `GlassCard` radius 32 padding 24:
  - `ScanFrame`: radius 24 padding 10 fill white .35 → di dalamnya preview kamera radius 24.
  - Area scan 250×250 (sesuai `qrbox:250`), sudut membulat, garis bingkai putih/plum.
  - `ResultCard`: margin-top 18, padding 18, radius 18, fill white .45, border white .80. Label `SCAN RESULT` 12 `#777`; nilai 16/600 plum, `word-break: break-word`.
  - `ActionRow`: gap 12, margin-top 20; dua tombol tinggi 52 radius 18 teks 14/700:
    - `Rescan` — fill white .55, border white .90, teks plum, ikon `fa-rotate`.
    - `Back` — gradient plum, border putih 2, teks putih, ikon `fa-arrow-left`.

**Perilaku:**
- Minta izin kamera; pilih kamera belakang (`back`/`rear`) bila ada, jika tidak kamera pertama.
- `fps ≈ 10` → `MobileScannerController(detectionSpeed: DetectionSpeed.normal, formats: [BarcodeFormat.qrCode], facingMode: CameraFacing.back)`.
- Saat terdeteksi: hentikan scanner (`controller.stop()`), tampilkan teks, getar halus (`HapticFeedback.mediumImpact`), tombol `Rescan` mengaktifkan ulang.
- Kamera gagal → teks `Camera access failed` di dalam result card + tombol `Coba Lagi`.
- `GAP G1`: belum ada endpoint verifikasi. Sediakan hook `onVerified(code)` yang memanggil `POST /api/qr/verify` bila tersedia; jika 404, tampilkan hasil apa adanya.

**Acceptance:** scan QR apa pun menampilkan isi persis; kamera berhenti setelah scan; tidak ada freeze saat kembali ke dashboard.

---

### 4.5 Absen (selfie + geofence) — `/attendance` (dari `absen.php`)

**Layout:**
- Tanpa PageHeader; satu kartu kaca radius 28 padding 24 max-width 620.
- Judul `Absen Lokasi` 32/700 center, margin-bottom 20.
- Preview kamera depan rasio 4:3 / 3:4, radius 20, border plum .08, shadow lembut.
- Textarea keterangan: min-height 90, radius 18, padding 14, fill white .80, placeholder `Keterangan singkat (opsional)`.
- Tombol `Absen Sekarang` tinggi 52+ (padding 15/18), radius 20, gradient plum, border putih 2, teks putih 15/700.

**Logika:**
- `kantorLat = -6.227920089300436`, `kantorLng = 106.80623240543774`, `maxDist = 100 m`.
- Ambil GPS `LocationAccuracy.high`, hitung `Geolocator.distanceBetween`.
- `> 100 m` → dialog error `Jarak Anda {x} meter dari kantor (maks 100m)`.
- Kamera tidak tersedia → `Tidak bisa mengakses kamera`.
- Lokasi tidak tersedia → `Lokasi belum tersedia` (saat tombol ditekan) / `Tidak bisa mengambil lokasi`.
- Kirim: `lat`, `lng`, `waktu` = ISO-8601 sekarang, `status` = `Masuk`, `device` = info perangkat, `keterangan`, `foto` = `data:image/jpeg;base64,...`.
- Sukses → dialog `Sukses` + pesan server → `/dashboard`.
- Gagal → dialog `Gagal` + pesan.

**Acceptance:** tombol tidak mengirim bila GPS belum siap; foto yang tersimpan bisa dibuka; jarak 101 m ditolak.

---

### 4.6 Absen Marketing — `/attendance/marketing` (dari `absen_marketing.php`)

Fungsi sama, perbedaan:
- Ada field `Jam Absen (WIB)` tipe waktu, default jam WIB sekarang (UTC+7).
- `keterangan` opsional.
- Kirim `waktu` = `HH:MM` (server menggabung dengan tanggal hari ini), tanpa `status`/`device` (server mengisi `Masuk` + user agent).
- Tombol dinonaktifkan sampai GPS dalam radius 100 m.
- **Redesign wajib:** file asli masih biru (`#0d47a1`), tanpa bottom nav. Pakai design system §3, tambahkan PageHeader `Absen Marketing`.

**Acceptance:** jam default benar meski zona perangkat bukan WIB; tombol disabled sebelum dalam radius.

---

### 4.7 Riwayat Absen — `/attendance/history` (dari `absen_history.php`)

**Layout:**
- Padding 24/18, bawah 120.
- Judul `Riwayat Absen Bulan {MMMM yyyy}` 42/700 center.
- Tombol `⬇ Download Bulan Ini` pill gradient plum, border putih 2, padding 14/22 radius 20, center.
- Kartu per minggu: radius 28, padding 22, judul `Minggu ke-{WW}` 30/700 dengan border-bottom hairline.
- Baris: status 14/700 plum; tanggal `dd MMM yyyy HH:mm` 12 `#726B74`; keterangan 12.
- Empty: `Tidak ada data absen bulan ini.` dalam kartu kaca.

**Data:** `GET /api/attendance?month=MM&year=YYYY` → kelompokkan dengan `ISOWeek` (`intl` tidak punya ISO week; gunakan `weekOfYear` kustom atau kirim `week` dari server).
**Download:** `GET /api/attendance/export?month&year` → simpan via `file_saver`/`share_plus`.
**Acceptance:** minggu kosong tidak muncul; file CSV terbuka di Excel dengan 7 kolom sesuai header PHP.

---

### 4.8 e-Marketing — `/marketing` (dari `menu_marketing.php`)

**Layout:**
- PageHeader: `e-Marketing` 32/800, subtitle `Marketing Workspace`, ikon `fa-bullhorn`.
- Kartu sambutan gradient plum .92→.82, radius 24, padding 20, teks `Welcome Back` 16/700 putih, nama 19.2/700 **putih** (source memakai `#2F2131` yang tidak terbaca — perbaiki menjadi putih).
- GlassCard radius 30 padding 24:
  - Judul `Marketing Applications` 18.4/700.
  - Grid `minmax(130, 1fr)`, gap 18; mobile 2 kolom.
  - Item: padding 20/12, radius 24, fill white .75→.45, border white .90; ikon 64 radius 20 gradient plum, ikon putih 24; label 14.7/700.
  - Menu: Aktivitas (`fa-magnet`), Absensi (`fa-envelope-open-text`), Riwayat (`fa-clock-rotate-left`), Konten (`fa-file-lines`, GAP), Analytics (`fa-chart-line`, GAP), Budgeting (`fa-wallet`, GAP).

**Acceptance:** 3 menu GAP menampilkan bottom sheet `Coming soon` (bukan 404); grid rapi di 360px.

---

### 4.9 Daftar Aktivitas — `/marketing/activities` (dari `activity.php`)

**Layout:**
- PageHeader `Marketing Activity` 32/800, subtitle `Prospect & Pipeline Management`, ikon `fa-chart-line`.
- Summary card gradient plum, radius 24, padding 20: label `Total Activities` 14.4 putih .9, nilai 32/800 **putih** (source `var(--gold)` = plum → tidak terbaca; perbaiki).
- Tombol `+ Add Activity` pill gradient, rata kanan, padding 14/20 radius 18.
- Kartu aktivitas: radius 30, padding 20, kaca.
  - Header: nama prospek 18.4/700; tipe bisnis 14.4 `#726B74`; tombol `Edit` pill plum padding 8/14 radius 14 teks 12/700.
  - Baris detail: padding 10 vertikal, border-bottom hairline; label 16/700 plum, nilai 16 `#555`; badge untuk brokerage/status/closing.
  - Baris: Class of Business, Producer, Business Development, Estimated Premium (`{curr} {number_format}`), Brokerage (`x%`), Status, Proposal Status, Closing Possibility (`x%`), Effective Date, Remark.
- Empty state: `No Activity Found` + `Start by creating your first marketing activity.`

**Data:** `GET /api/activities` (difilter user).
**Acceptance:** nominal rata ribuan tanpa desimal; remark multiline; edit membawa id.

---

### 4.10 Form Activity — `/marketing/activities/new` & `/:id/edit` (dari `add_activity.php`, `edit_activity.php`)

**Layout:**
- PageHeader `Add Activity` / `Edit Activity`, subtitle `Create New Marketing Opportunity`, ikon 📈 (atau `fa-chart-line`).
- Kartu kaca max-width 1100 (desktop) / 100% (mobile), padding 28, radius 32.
- Tiga section dengan judul 17.6/700 + border-bottom hairline, margin-bottom 28:
  1. **Business Information**: Producer*, Business Development*, Type of Business* (dropdown: Cross Selling/Direct/Bank/Agent), Client/Prospect Name*, Class of Business, Placement Handler, Effective Date, Currency.
  2. **Premium & Brokerage**: Estimated Premium, Brokerage (%), Estimated Brokerage, Existing Insurer, Existing Broker, Closing Possibility (%).
  3. **Proposal & Status**: Submit TSun (date), Proposal Status, Status (Open/Bind/Loss), Remark (textarea 5 baris).
- Grid `minmax(260, 1fr)` gap 14; input tinggi ±50, radius 18, fill white .65.
- Aksi: `Save Activity` (primer, flex 1, tinggi 56, radius 20) + `Cancel` (sekunder, tinggi 56) → mobile stacked.
- Validasi wajib: producer, business_development, client_prospect_name. Pesan: `Missing Information` + `{field} is required.`

**Perbedaan edit:** prefill semua nilai; tombol `Update`; setelah sukses snackbar `Activity updated successfully!` lalu kembali.
**GAP G2:** tombol simpan pada mode baru harus benar-benar `POST /api/activities`.
**Acceptance:** angka menerima desimal; tanggal format `yyyy-MM-dd` ke API; keyboard tidak menutupi tombol simpan.

---

### 4.11 Profil — `/profile` (dari `profile.php`)

**Layout:**
- PageHeader `My Profile` 32/800, subtitle `Employee Information`, ikon `fa-user`.
- Kartu kaca radius 30 padding 24:
  - Avatar 96 lingkaran gradient plum, border putih 3, ikon putih 34.
  - Nama 23.2/700, email 16 `#726B74`.
  - Tiga info card (radius 18, padding 16, fill white .55, border white .75): `USERNAME`, `EMPLOYEE ID`, `DIVISION` — label 12 uppercase letter-spacing .5 `#777`, nilai 16/600 plum.
  - Section `Approval Hierarchy` 18.4/700 margin-top 28.
  - Kartu manajer: nama 16/700, pill level (fill plum .15, teks plum 12/700), email 14.4 `#726B74`.

**Data:** `GET /api/profile` → `{username, fullname, email, employeeId, division, managers:[{fullname, level, email}]}`.
**Acceptance:** bila tidak ada manajer, section disembunyikan; teks panjang wrap.

---

### 4.12 Lokasi — `/location` (dari `location.php`)

**Layout:**
- PageHeader `My Location` 32/800, subtitle `Current GPS Position`, ikon `fa-location-dot`.
- Kartu peta radius 28, tinggi 72% viewport, border putih .90, shadow.
- Overlay loading: putih .75 + spinner + `Loading location...`.
- Footer info di dalam kartu: label `GPS Coordinates` 12 `#777`, nilai `lat, lng` 6 desimal 16/600.
- Marker popup: `You Are Here` + koordinat.
- Gagal → dialog `Location Failed` / `Please enable GPS and allow location access.`

**Teknis:** `flutter_map` + `TileLayer(urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png', maxZoom: 19, userAgentPackageName: ...)` + `MarkerLayer`. Zoom awal 17.
**Acceptance:** peta tetap interaktif; attribution OSM terlihat; tidak crash tanpa internet (tile abu-abu + pesan).

---

### 4.13 T-Office — `/office` (dari `t-office.php`)

**Layout:**
- Judul `T-Office` 48/800 center; subtitle `Centralized office administration` 16 `#6B6670` center.
- Grid `minmax(350, 1fr)` gap 20 (mobile 1 kolom).
- Board: radius 28, kaca; header gradient plum .95→.85, padding 18/22, teks putih 16/700 + ikon; badge count pill plum terang **putih** (source `var(--gold)` = plum → perbaiki jadi putih).
- Body padding 20; baris task: judul + count, padding 12, border-bottom hairline; empty `There is nothing for now` abu.
- Tombol `View Details` full-width gradient radius 18 padding 12 → `/office/:module`.

**Data statis yang harus dipertahankan:**

| Modul | Key | Count | Item |
|---|---|---|---|
| e-Letter | `letter` | 41 | Agreement 15, Internal Memo 2, Letterhead 12, Minute of Meeting 7, Power of Attorney 2, Proposal 1, Statement Letter 1 |
| e-Form | `form` | 8 | Operational 2, Cash Receipt 2, Settlement 2, Attendance Approval 2 |
| e-Booking | `booking` | 0 | — |
| e-Delivery | `delivery` | 0 | — |
| e-Library | `library` | 0 | — |

**Acceptance:** badge menampilkan 0; detail page menampilkan judul modul + tombol kembali.

---

### 4.14 Detail T-Office — `/office/:module` (dari `office_detail.php`)

Placeholder minimal: judul modul 24/600, tombol `← Back`. Bila nanti ada data, ganti dengan list item.

---

### 4.15 Komponen global

**GlassBottomNav** (dari `bottom-nav.html`):
- Posisi fixed: kiri/kanan 12, bawah `12 + safeArea.bottom`, tinggi 78, radius 34, max-width 656.
- Fill gradient 165° `rgba(47,33,49,.64) → .46`; border putih .42 (atas .68); shadow nav; blur sigma 26.
- 5 slot: Home, Absen, FAB QR, Lokasi, Profil.
- Item: min-width 68, padding 8/10, radius 22, ikon 20 + label 11/600, warna putih .88.
- Item aktif: fill gradient plum .45→putih .22, border putih .46, teks putih 700, shadow.
- FAB: 62×62, radius 31, `top: -26`, gradient plum .90→.82, border putih 2, ring putih .32 3px, ikon QR putih 30.
- Mobile ≤480: tinggi 74, item min-width 56, ikon 18, label 10, FAB 58.
- Aksi: Home→`/dashboard`, Absen→`/attendance`, FAB→`/scan`, Lokasi→`/location`, Profil→`/profile`.

**FloatingCopilotOrb** — hanya dashboard; lihat §4.3.

**OfflineBanner** — dengarkan `connectivity_plus`; tampil di bawah header.

---

## 5. Arsitektur Flutter

### 5.1 Struktur folder

```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── theme/
│   │   ├── app_colors.dart
│   │   ├── app_spacing.dart
│   │   ├── app_theme.dart
│   │   └── app_shadows.dart
│   ├── widgets/
│   │   ├── app_background.dart
│   │   ├── glass_card.dart
│   │   ├── page_header.dart
│   │   ├── section_heading.dart
│   │   ├── primary_button.dart
│   │   ├── secondary_button.dart
│   │   ├── pill_badge.dart
│   │   ├── glass_bottom_nav.dart
│   │   ├── copilot_orb.dart
│   │   ├── loading_overlay.dart
│   │   └── empty_state.dart
│   ├── network/
│   │   ├── api_client.dart
│   │   └── api_exception.dart
│   ├── storage/session_store.dart
│   └── utils/{formatters.dart, geo.dart, iso_week.dart}
├── routing/app_router.dart
└── features/
    ├── splash/presentation/splash_page.dart
    ├── auth/{data/auth_repository.dart, presentation/login_page.dart, presentation/auth_controller.dart}
    ├── dashboard/{data/dashboard_repository.dart, presentation/dashboard_page.dart, presentation/widgets/*}
    ├── scan/presentation/scan_page.dart
    ├── attendance/{data/attendance_repository.dart, presentation/attendance_page.dart, marketing_attendance_page.dart, history_page.dart}
    ├── marketing/{data/activity_repository.dart, presentation/marketing_page.dart, activity_list_page.dart, activity_form_page.dart}
    ├── profile/{data/profile_repository.dart, presentation/profile_page.dart}
    ├── location/presentation/location_page.dart
    └── office/{data/office_repository.dart, presentation/office_page.dart, office_detail_page.dart}
```

### 5.2 Package (pin versi saat implementasi)

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_riverpod: ^2.6.1
  go_router: ^14.6.2
  dio: ^5.7.0
  mobile_scanner: ^6.0.0
  camera: ^0.11.0
  geolocator: ^13.0.1
  flutter_map: ^7.0.2
  latlong2: ^0.9.1
  intl: ^0.19.0
  font_awesome_flutter: ^10.8.0
  flutter_secure_storage: ^9.2.2
  shared_preferences: ^2.3.3
  connectivity_plus: ^6.1.0
  device_info_plus: ^11.1.0
  permission_handler: ^11.3.1
  image: ^4.3.0
  file_saver: ^0.2.14
  share_plus: ^10.1.2
  url_launcher: ^6.3.1
  cached_network_image: ^3.4.1
  flutter_svg: ^2.0.14      # hanya jika logo SVG dipakai
```

Jalankan `flutter pub outdated` sebelum mengunci versi.

### 5.3 Routing

```dart
final router = GoRouter(
  initialLocation: '/splash',
  redirect: (context, state) {
    final loggedIn = ref.read(sessionProvider).isAuthenticated;
    final onAuth = state.matchedLocation == '/login' || state.matchedLocation == '/splash';
    if (!loggedIn && !onAuth) return '/login';
    if (loggedIn && onAuth) return '/dashboard';
    return null;
  },
  routes: [
    GoRoute(path: '/splash', builder: (_, __) => const SplashPage()),
    GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
    GoRoute(path: '/dashboard', builder: (_, __) => const DashboardPage()),
    GoRoute(path: '/scan', builder: (_, __) => const ScanPage()),
    GoRoute(path: '/attendance', builder: (_, __) => const AttendancePage()),
    GoRoute(path: '/attendance/marketing', builder: (_, __) => const MarketingAttendancePage()),
    GoRoute(path: '/attendance/history', builder: (_, __) => const AttendanceHistoryPage()),
    GoRoute(path: '/marketing', builder: (_, __) => const MarketingPage()),
    GoRoute(path: '/marketing/activities', builder: (_, __) => const ActivityListPage()),
    GoRoute(path: '/marketing/activities/new', builder: (_, __) => const ActivityFormPage()),
    GoRoute(path: '/marketing/activities/:id/edit', builder: (_, s) => ActivityFormPage(id: int.parse(s.pathParameters['id']!))),
    GoRoute(path: '/profile', builder: (_, __) => const ProfilePage()),
    GoRoute(path: '/location', builder: (_, __) => const LocationPage()),
    GoRoute(path: '/office', builder: (_, __) => const OfficePage()),
    GoRoute(path: '/office/:module', builder: (_, s) => OfficeDetailPage(module: s.pathParameters['module']!)),
  ],
);
```

### 5.4 State

- `SessionNotifier` (`riverpod`): `{token, fullname, email}`; persist di `flutter_secure_storage`.
- `menusProvider` (FutureProvider), `profileProvider`, `activitiesProvider(id)`, `attendanceHistoryProvider(month, year)`.
- Form memakai `StatefulWidget` + `TextEditingController` (cukup; tidak perlu codegen).
- Error: satu `ApiException` dengan `code` + `message`, ditampilkan lewat dialog/`SnackBar`.

### 5.5 GlassCard yang benar (shadow di luar, blur di dalam)

```dart
class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(24),
    this.radius = 30,
    this.blurSigma = 22,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final double blurSigma; // 22 ≈ blur(22px); turunkan bila performa berat

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(radius),
        boxShadow: const [
          BoxShadow(color: Color(0x1F2F2131), blurRadius: 50, offset: Offset(0, 25)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
          child: Stack(
            children: [
              Container(
                padding: padding,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  gradient: const LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [Color(0x94FFFFFF), Color(0x2EFFFFFF)],
                  ),
                  border: Border.all(color: const Color(0xE6FFFFFF)),
                ),
                child: child,
              ),
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(radius),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Colors.white.withValues(alpha: 0.9), Colors.transparent],
                        stops: const [0.0, 0.06],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
```

### 5.6 Bottom nav (kerangka)

```dart
class GlassBottomNav extends StatelessWidget {
  const GlassBottomNav({super.key, required this.active});
  final NavTab active; // home, attendance, location, profile

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.bottomCenter,
      child: Padding(
        padding: EdgeInsets.only(left: 12, right: 12, bottom: 12 + MediaQuery.paddingOf(context).bottom),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 656),
          child: SizedBox(
            height: 78,
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.center,
              children: [
                // bar kaca
                ClipRRect(
                  borderRadius: BorderRadius.circular(34),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 13, sigmaY: 13),
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(34),
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft, end: Alignment.bottomRight,
                          colors: [Color(0xA32F2131), Color(0x752F2131)],
                        ),
                        border: Border.all(color: const Color(0x6BFFFFFF)),
                        boxShadow: const [
                          BoxShadow(color: Color(0x5C2F2131), blurRadius: 44, spreadRadius: -6, offset: Offset(0, 20)),
                        ],
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [ /* Home, Absen, spacer FAB, Lokasi, Profil */ ],
                      ),
                    ),
                  ),
                ),
                // FAB QR
                Positioned(
                  top: -26,
                  child: _QrFab(onTap: () => context.push('/scan')),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

---

## 6. Kontrak API

> **Kedua opsi di bawah memakai tabel existing di `tsundb`. Tidak ada tabel, kolom, index, atau database baru yang dibuat untuk API.** Endpoint JSON hanyalah pembungkus query yang sudah ada.

### 6.1 Opsi A — pakai PHP yang ada (cepat, kurang rapi)

- `dio` + `dio_cookie_manager` + `persist_cookie`, `baseUrl` = host PHP.
- Login harus memakai endpoint JSON baru `api_login.php` (meniru `auth.php`) karena `login.php` mengembalikan HTML + redirect.
- Semua respons HTML (mis. `office_detail.php`) tidak bisa diparse → ganti dengan endpoint JSON.

### 6.2 Opsi B — endpoint JSON tipis di atas tabel existing (direkomendasikan)

Base: `https://host/api`. Auth: `Authorization: Bearer <token>`. Format sukses `{"success":true,"data":...}`; gagal `{"success":false,"code":"...","message":"..."}`.

| Method | Path | Body / Query | Respons |
|---|---|---|---|
| POST | `/auth/login` | `{email, password}` | `{success, token, user:{username, fullname, email, employeeId, division}}` |
| POST | `/auth/logout` | — | `{success}` |
| GET | `/me` | — | `user` |
| GET | `/menus` | — | `[{menuName, icon, link, route}]` |
| GET | `/profile` | — | `{user, managers[]}` |
| POST | `/attendance` | `{lat, lng, waktu, status, device, keterangan, foto}` (foto data-URL) | `{success, id, message}` |
| POST | `/attendance/marketing` | `{lat, lng, waktu:"HH:MM", keterangan, foto}` | `{success, message}` |
| GET | `/attendance` | `?month=11&year=2026` | `[{id, waktu, status, keterangan, lat, lng, fotoUrl, week}]` |
| GET | `/attendance/export` | `?month&year` | `text/csv` (7 kolom) |
| GET | `/activities` | `?mine=true` | `[Activity]` |
| POST | `/activities` | `ActivityInput` | `{success, id}` |
| GET | `/activities/{id}` | — | `Activity` |
| PUT | `/activities/{id}` | `ActivityInput` | `{success}` |
| GET | `/office/summary` | — | `[{key,title,icon,count,items:[{label,count}]}]` |
| GET | `/office/{module}` | — | `{key,title,items[]}` |
| POST | `/qr/verify` | `{code}` | `{valid, type, message}` |

**ActivityInput:**
```json
{
  "producer": "string",
  "business_development": "string",
  "type_of_business": "Cross Selling|Direct|Bank|Agent",
  "client_prospect_name": "string",
  "class_of_business": "string",
  "placement_handler": "string",
  "effective_date": "YYYY-MM-DD",
  "curr": "IDR|USD",
  "estimated_premium": 0.0,
  "percent_brokerage": 0.0,
  "estimated_brokerage": 0.0,
  "existing_insurer": "string",
  "existing_broker": "string",
  "closing_possibility": 0.0,
  "submit_tsun": "YYYY-MM-DD",
  "proposal_status": "string",
  "status": "Open|Bind|Loss",
  "remark": "string"
}
```

**Kode error:** `AUTH_INVALID`, `AUTH_EXPIRED`, `VALIDATION`, `GEO_OUT_OF_RANGE` (sertakan `distance`), `PHOTO_INVALID`, `NOT_FOUND`, `SERVER`.

**Pemetaan PHP → API:**

| PHP | API |
|---|---|
| `login.php` / `auth.php` | `POST /auth/login` |
| `dashboard.php` (SP menu) | `GET /menus` |
| `profile.php` | `GET /profile` |
| `submit_absen.php` | `POST /attendance` |
| `submit_absen_marketing.php` | `POST /attendance/marketing` |
| `absen_history.php` | `GET /attendance` |
| `download_absen.php` | `GET /attendance/export` |
| `activity.php` | `GET /activities` |
| `add_activity.php` | `POST /activities` (baru) |
| `edit_activity.php` | `GET/PUT /activities/{id}` |
| `t-office.php` | `GET /office/summary` |
| `office_detail.php` | `GET /office/{module}` |
| `camera_qr.php` | `POST /qr/verify` (baru) |

---

## 7. Database — tabel existing, TANPA tabel baru

**Aturan keras:** dokumen ini **tidak membuat tabel, kolom, index, view, atau database baru**. Semua fitur memakai objek yang sudah ada di `tsundb`. Karena itu blok `CREATE TABLE` sengaja tidak disertakan — yang ada hanya inventaris kolom yang benar-benar dipakai source.

### 7.1 Inventaris tabel existing

| Tabel | Kolom yang terbukti dipakai | Dipakai di |
|---|---|---|
| `m_login` | `id`, `username`, `password`, `fullname`, `email`, `m_employee_id`, `is_active`, `roleid`* | login, profil, SP menu |
| `m_division` | `m_division_id`, `m_division_name` | profil |
| `m_mapping_disposition` | `by_employee_username`, `pic_employee_username`, `pic_employee_id`, `pic_employee_fullname`, `pic_employee_level`, `pic_employee_email`, `m_division_id` | profil (Approval Hierarchy) |
| `m_activity` | `id`, `producer`, `business_development`, `type_of_business`, `client_prospect_name`, `class_of_business`, `placement_handler`, `effective_date`, `curr`, `estimated_premium`, `percent_brokerage`, `estimated_brokerage`, `existing_insurer`, `existing_broker`, `closing_possibility`, `submit_tsun`, `proposal_status`, `status`, `remark`, `created_at` | activity, dashboard |
| `absen_log` | `id` (implisit), `email`, `waktu`, `lat`, `lng`, `status`, `device`, `keterangan`, `foto_path`, `created_at` | absen, riwayat, CSV |
| `menus`, `role_menu_access` | dibaca di dalam `sp_get_user_menus_by_email` via `m_login.roleid`* | dashboard |

`*` Terverifikasi 2026-11-24 lewat isi SP; bukan hasil query langsung pada sesi ini. Cukup dibaca, jangan diubah.

### 7.2 Objek existing lain

- SP `sp_get_user_menus_by_email(p_email)` → `menu_name`, `icon`, `link` (hanya `parent_menu_id IS NULL`).
- Folder `uploads/` untuk `foto_path`.

### 7.3 Larangan & penanganan state

- **Dilarang:** `CREATE TABLE`, `ALTER TABLE`, `DROP`, index baru, kolom baru untuk token/QR/session/log.
- State login: `$_SESSION`/cookie (opsi A) atau file/session store (opsi B) — bukan tabel baru.
- QR verification (GAP G1): bila nanti perlu menyimpan hasil, pakai `absen_log` existing atau tunda fitur; jangan bikin tabel QR.
- Duplikat absen: cek dengan `SELECT` sebelum `INSERT`, bukan dengan menambah unique key.

**Hardening tanpa ubah skema:** hash password di kolom `password` existing, secret DB ke env var, batas ukuran foto ≤ 4 MB, dan filter aktivitas per user di query (bukan kolom baru).

**Mapping menu icon (dari `dashboard.php`, pertahankan):**

| Keyword pada `menu_name` | File ikon |
|---|---|
| marketing | `combo-chart.png` |
| sales | `briefcase.png` |
| client | `goal.png` |
| human | `conference-call.png` |
| hc | `name-tag.png` |
| absen | `calendar.png` |
| attendance | `alarm-clock.png` |
| leave | `airplane-take-off.png` |
| cuti | `beach.png` |
| placement | `handshake.png` |
| servicing | `headset.png` |
| claim | `security-checked.png` |
| mail | `document.png` |
| reimburse | `wallet.png` |
| finance | `money-bag.png` |
| office | `office.png` |
| ga | `layers.png` |
| library | `laptop.png` |
| risk | `shield.png` |
| compliance | `scales.png` |
| audit | `search.png` |
| qr | `qr-code.png` |
| scan | `camera.png` |
| profile | `user-male-circle.png` |
| report | `pie-chart.png` |
| dashboard | `server.png` |
| helpdesk/support | `headset.png` |
| fallback | `diamond.png`, lalu ikon `fa-gem` |

---

## 8. Aset

| Kebutuhan | Sumber di repo | Catatan |
|---|---|---|
| Logo Talisman | remote `https://talisman.co.id/assets/img/logo-mark.png` | Unduh + bundel (`assets/images/logo-mark.png`) |
| Banner dashboard (TeAM) | remote `.../files/Templates/asset/TeAM.png` | Bundel atau `cached_network_image` |
| Logo jaringan | `asset/aesis-logo.png`, `GBN logo.jpg`, `trc.png`, `UNIBA-Partners.jpg`, `WBN-logo.png`, `BSI_*.png` | Beberapa nama remote (`IBN-Logo.png`, `wing-logo-green.png`) tidak ada di folder → pakai placeholder/unduh |
| Ikon 3D menu | `asset/*.png` (lihat tabel §7) | 44×44 render, simpan resolusi 132×132 |
| Ikon sosial | remote icons8 (FB/IG/LinkedIn) | Bundel 28×28 |
| Copilot | `asset/microsoft-copilot.png` / `uploads/copilot.png` | 32×32 |
| Splash & app icon | `asset/SplashScreen_2KPixel.png`, `asset/00_TSUN.png` | Pakai `flutter_launcher_icons` + `flutter_native_splash` |
| Referensi visual | `asset/Interface_TSUN-01..16.jpg`, `screen3.jpg`, `blue.jpeg`, `blue2.png` | Hanya referensi, bukan aset produksi |

Ikon Font Awesome yang dipakai (gunakan `font_awesome_flutter`): `fa-qrcode`, `fa-home`, `fa-clock`, `fa-map-marker-alt`, `fa-user`, `fa-rotate`, `fa-arrow-left`, `fa-rotate-left`, `fa-right-to-bracket`, `fa-envelope`, `fa-lock`, `fa-chart-line`, `fa-pen`, `fa-plus`, `fa-bullhorn`, `fa-magnet`, `fa-envelope-open-text`, `fa-file-lines`, `fa-wallet`, `fa-location-dot`, `fa-star`, `fa-gem`, `fa-calendar-check`, `fa-box`, `fa-book-open`.

---

## 9. Visual QA

1. **Golden test** pada 390×844 (iPhone 14) dan 360×800 (Android umum), DPR 3.
2. Toleransi diff maksimum 0,5% piksel untuk komponen statis; blur/shadow diperiksa manual.
3. Checklist per layar: radius, padding, ukuran font/weight, warna teks, tinggi tombol, jarak bottom nav, safe area.
4. Uji 320px (small) dan 768px (tablet): grid menu dashboard harus 3 kolom di ≤420, kartu max-width tetap.
5. Uji dark mode: **tetap terang** (app memaksa light).
6. Uji teks panjang (nama 40 karakter, remark 500 karakter) — wrap tanpa overflow.
7. Uji offline: banner muncul, tile peta abu-abu, error API memakai dialog.

---

## 10. Rencana Implementasi (Phase 0–9)

| Phase | Isi | DoD |
|---|---|---|
| **0. Bootstrap** | `flutter create`, folder, `pubspec`, font Figtree, theme, routing kosong | `flutter analyze` bersih; app jalan |
| **1. Design system** | `AppBackground`, `GlassCard`, `PageHeader`, tombol, badge, input, `GlassBottomNav`, `LoadingOverlay` | Semua komponen punya golden test |
| **2. Auth** | Splash, login, session store, redirect, logout | Login sukses/gagal, session persist setelah restart |
| **3. Dashboard** | Header user, banner, Executive Menu, networks, sosial, copilot, offline | 1:1 dengan `dashboard.php` di 390×844 |
| **4. QR** | Izin kamera, scan, stop, rescan, result card | Scan nyata berhasil, teks tampil |
| **5. Absensi** | Kamera depan, GPS, geofence, kirim, riwayat, CSV | Absen tersimpan + riwayat + CSV terunduh |
| **6. Marketing** | Menu, list, form create/edit | CRUD nyata (bukan GAP) |
| **7. Profil/Lokasi/Office** | Profil + hierarki, peta, 5 board | Semua route tanpa 404 |
| **8. Backend API** | Endpoint §6 di atas tabel existing, auth token, validasi, filter user — **tanpa `CREATE`/`ALTER`** | Test HTTP hijau + bukti tidak ada perubahan skema |
| **9. Polish & release** | Golden, aksesibilitas, ikon app, splash native, build | APK/AAB release, crash-free |

---

## 11. Prompt Siap Pakai

### 11.1 Prompt induk (tempel sekali di awal sesi)

```text
Kamu adalah senior Flutter engineer. Bangun ulang aplikasi "Talisman Employee Portal"
1:1 dari spesifikasi FLUTTER_REBUILD_SPEC.md yang saya lampirkan.

Aturan:
- Ikuti design system §3 tanpa improvisasi warna/ukuran. Font wajib Figtree yang dibundel.
- Target utama Android; iOS tetap kompilasi.
- Setiap layar harus punya golden test pada 390x844.
- Jangan menambah fitur di luar spesifikasi. Tandai GAP, jangan dikarang.
- Dilarang membuat tabel/kolom/index baru; semua baca/tulis lewat tabel existing di database `tsundb`.
- Selesaikan satu Phase (§10) lalu tunjukkan: file yang dibuat, perintah verifikasi
  (flutter analyze, flutter test), dan screenshot/golden hasil.
- Jangan lanjut Phase berikutnya sebelum saya setujui.
```

### 11.2 Prompt per phase

```text
Phase 0 — Bootstrap:
Buat proyek Flutter (org id.co.talisman.employee), pasang font Figtree 300-800,
theme dari §3.3, routing dari §5.3 dengan halaman placeholder, dan AppBackground §3.2.
DoD: flutter analyze bersih, aplikasi menampilkan background + teks Figtree.
```

```text
Phase 1 — Design system:
Implementasikan GlassCard (§5.5), PageHeader, SectionHeading, PrimaryButton,
SecondaryButton, PillBadge, InputGlass, GlassBottomNav (§5.6), LoadingOverlay,
EmptyState. Buat halaman "kitchen sink" yang menampilkan semua komponen.
DoD: golden test 390x844 untuk kitchen sink; tidak ada overflow di 320px.
```

```text
Phase 3 — Dashboard:
Implementasikan §4.3 persis: header sticky, banner, grid Executive Menu (ikon 3D lokal),
slider Global Networks, Connect with Us, Copilot orb draggable, offline banner,
loading overlay. Data menu dari GET /api/menus dengan fallback 6 item.
DoD: golden test sama dengan dashboard.php pada 390x844; slider snap; FAB tidak tertutup.
```

(Lanjutkan pola yang sama untuk Phase 4–9, merujuk nomor bagian.)

---

## 12. Estimasi Token Menjalankan Dokumen Ini

### 12.1 Metodologi

- Teks Indonesia + Markdown ≈ **3,3 karakter/token**; kode Dart/YAML ≈ **3,8 karakter/token**.
- Ukuran dokumen ini: **69.430 karakter / 1.349 baris** ≈ **± 20.400 token** (sekali baca).
- Setiap sesi/percakapan baru membawa ulang: system prompt + definisi tool ± **8.000–20.000 token**.
- Output (kode yang ditulis) dihitung terpisah dari input (dokumen + file yang dibaca ulang).
- Estimasi di bawah untuk **satu agent yang mengerjakan seluruh aplikasi**, bukan untuk manusia yang membaca.

### 12.2 Estimasi output per modul

| Modul | File Dart (perkiraan) | Output token |
|---|---|---|
| Bootstrap + theme + routing | 8 | 3.500 |
| Design system (10 komponen) | 12 | 7.000 |
| Splash + login + auth | 6 | 5.500 |
| Dashboard + copilot + header | 8 | 11.000 |
| QR scanner | 2 | 5.500 |
| Absensi + geofence + kamera | 5 | 8.500 |
| Riwayat + CSV | 3 | 7.000 |
| Menu marketing | 1 | 3.500 |
| Activity list | 2 | 6.000 |
| Activity form (new/edit) | 2 | 8.500 |
| Profil | 2 | 5.000 |
| Lokasi (peta) | 2 | 6.000 |
| T-Office + detail | 3 | 6.000 |
| Backend API PHP (opsi B) | 12 | 18.000 |
| Test + golden + perbaikan | 10 | 15.000 |
| **Subtotal output** | **78** | **± 116.000** |

### 12.3 Estimasi total per skenario

| Skenario | Cakupan | Input | Output | Total |
|---|---|---|---|---|
| **S1 — Core demo** | Splash, login, dashboard, QR, absen, riwayat (6 layar) | ± 180.000 | ± 35.000 | **± 215.000** |
| **S2 — Paritas penuh (PHP tetap)** | 14 layar + komponen + test dasar | ± 620.000 | ± 95.000 | **± 715.000** |
| **S3 — Paritas + backend REST + rilis** | S2 + API baru + 78 file + golden + build | ± 980.000 | ± 150.000 | **± 1.130.000** |

Rincian input S2 (mengapa besar): dokumen dibaca ulang ± 10–12 kali (10×20k = 200k), file kode yang sudah ada dibaca ulang tiap iterasi (± 250k), percakapan/error/log (± 120k), system prompt + tool per sesi (± 50k).

**Anggaran yang disarankan:**
- S2: siapkan **900.000 token** (buffer 25%).
- S3: siapkan **1.400.000 token** (buffer 25%).
- Bila memakai model berharga $3/1M input dan $15/1M output: S2 ≈ **$3,3**; S3 ≈ **$5,2** (harga berubah-ubah, hanya indikasi orde besar).

### 12.4 Cara menghemat 30–50%

1. Pecah dokumen menjadi 4 file: `00-design-system.md`, `01-auth-dashboard.md`, `02-attendance-qr.md`, `03-marketing-profile-office.md`. Muat hanya file phase yang dikerjakan.
2. Mulai sesi baru per phase (context bersih) dan sertakan hanya §3 + §4.x + §5 yang relevan.
3. Minta agent menulis **satu layar per turn**, bukan seluruh aplikasi sekaligus.
4. Simpan hasil `flutter analyze`/test sebagai ringkasan, jangan tempel log penuh berulang.
5. Gunakan `flutter test --update-goldens` sekali, lalu bandingkan tanpa membaca gambar.
6. Untuk aset, salin file langsung — jangan minta agent menulis ulang base64.

---

## 13. Risiko & Keputusan Terbuka

| # | Risiko | Dampak | Mitigasi |
|---|---|---|---|
| R1 | `BackdropFilter` mahal di Android low-end | Jank saat scroll | Batasi blur pada kartu besar; sediakan `reduceEffects` untuk device RAM < 3 GB |
| R2 | CSS inset highlight tidak ada di Flutter | Tampilan kurang “kaca” | Overlay garis gradien putih (§3.4) |
| R3 | Izin kamera/GPS ditolak permanen | Fitur absen mati | Layar penjelasan + tombol buka Settings (`permission_handler`) |
| R4 | GPS akurasi rendah di dalam gedung | Geofence 100 m salah vonis | Tampilkan `accuracy`; tolak bila accuracy > 50 m atau minta ulang |
| R5 | Base64 foto besar | Request lambat/timeout | Kompres ke lebar 1280 px, kualitas 80, batas 4 MB |
| R6 | Backend HTTP `192.168.0.3` | iOS ATS blokir | HTTPS atau `NSAllowsLocalNetworking` untuk dev |
| R7 | `sp_get_user_menus_by_email` mengembalikan link mati | 404 | Route resolver + halaman “Menu belum tersedia” |
| R8 | Password plaintext | Keamanan | Migrasi hash sebelum rilis |
| R9 | Timezone | Absen salah hari | Semua tanggal server `Asia/Jakarta`; klien kirim ISO + offset |
| R10 | Versi package berubah | Build gagal | Kunci versi di `pubspec.lock`, uji `flutter pub outdated` |
| R11 | Tergoda membuat tabel baru untuk token/QR/log | Melanggar aturan “tanpa tabel baru” | Pakai session/file atau `absen_log` existing; ajukan ke user bila benar-benar butuh skema |

**Keputusan yang harus diambil user sebelum Phase 8:**
1. Opsi A (PHP tetap) atau Opsi B (REST baru)?
2. QR diverifikasi ke apa? (absensi kantor, tiket, dokumen?)
3. “Add Activity” menyimpan ke `m_activity` dengan `email` pemilik — setuju?
4. Apakah 3 menu marketing (Konten/Analytics/Budgeting) disembunyikan atau dibuat?

---

## 14. Checklist Acceptance (binary)

- [ ] Tidak ada warna selain `#2F2131`/putih/abu netral di seluruh UI.
- [ ] Semua teks memakai Figtree (cek `TextStyle.fontFamily` runtime).
- [ ] Splash 2,5 detik + progress 2,3 detik.
- [ ] Login menampilkan error yang sama dengan PHP.
- [ ] Dashboard: banner, grid menu, slider jaringan, sosial, copilot, nav — semua ada.
- [ ] Ikon menu memakai PNG 3D lokal sesuai tabel keyword.
- [ ] QR memakai kamera belakang, berhenti setelah scan, tombol Rescan berfungsi.
- [ ] Absen menolak jarak > 100 m dan menampilkan jarak aktual.
- [ ] Foto absen tersimpan dan dapat dibuka dari riwayat.
- [ ] Riwayat dikelompokkan per minggu ISO + tombol CSV.
- [ ] Activity list menampilkan 10 field + badge.
- [ ] Form activity menyimpan data baru (bukan no-op).
- [ ] Profil menampilkan hierarki atasan; section hilang bila kosong.
- [ ] Peta menampilkan marker + koordinat 6 desimal.
- [ ] T-Office menampilkan 5 board dengan count yang benar.
- [ ] Bottom nav: 5 item, FAB menonjol 26 px, aktif sesuai halaman.
- [ ] Golden test 390×844 lulus untuk minimal 10 layar.
- [ ] `flutter analyze` 0 issue, `flutter test` hijau.
- [ ] Tidak ada `CREATE TABLE`/`ALTER TABLE`/`DROP`; hanya membaca & menulis tabel existing di `tsundb`.
- [ ] APK release terpasang dan tidak crash saat izin ditolak.

---

## Lampiran A — Cheatsheet CSS → Flutter

| CSS | Flutter |
|---|---|
| `border-radius:32px` | `BorderRadius.circular(32)` |
| `linear-gradient(145deg, a, b)` | `LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors:[a,b])` |
| `radial-gradient(circle at X% Y%, c, transparent S%)` | `ui.Gradient.radial(center, farthest*S, [c, transparent])` |
| `backdrop-filter: blur(24px)` | `BackdropFilter(filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12))` |
| `box-shadow: 0 25px 50px rgba(...)` | `BoxShadow(blurRadius: 50, offset: Offset(0,25), color: ...)` |
| `inset 0 1px 1px rgba(255,255,255,.9)` | overlay `LinearGradient` putih 1px (tidak ada inset shadow) |
| `display:flex; gap:12px` | `Row/Column` + `SizedBox(width/height: 12)` atau `Wrap(spacing:12)` |
| `grid-template-columns: repeat(auto-fit,minmax(92px,1fr))` | `GridView` + `SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 92, mainAxisExtent: ...)` |
| `position:fixed; left/right:12px` | `Align(bottomCenter)` + `Padding` + `ConstrainedBox(maxWidth:656)` |
| `text-transform:uppercase; letter-spacing:.5px` | `TextStyle(fontFeatures: [FontFeature.enable('case')])`? → gunakan `text.toUpperCase()` + `letterSpacing: 0.5` |
| `transition:.25s cubic-bezier(.22,1,.36,1)` | `Curves.easeOutQuint` (mendekati) |
| `@media(max-width:480px)` | `LayoutBuilder` / `MediaQuery.sizeOf(context).width <= 480` |

## Lampiran B — Daftar string UI (verbatim)

`QR Scanner`, `Scan Attendance QR Code`, `SCAN RESULT`, `Waiting for QR code...`, `Rescan`, `Back`,
`Absen Lokasi`, `Keterangan singkat (opsional)`, `Absen Sekarang`, `Jam Absen (WIB)`,
`Riwayat Absen Bulan {MMMM yyyy}`, `⬇ Download Bulan Ini`, `Minggu ke-{WW}`, `Tidak ada data absen bulan ini.`,
`My Profile`, `Employee Information`, `USERNAME`, `EMPLOYEE ID`, `DIVISION`, `Approval Hierarchy`,
`My Location`, `Current GPS Position`, `GPS Coordinates`, `Loading location...`, `You Are Here`,
`Location Failed`, `Please enable GPS and allow location access.`,
`Marketing Activity`, `Prospect & Pipeline Management`, `Total Activities`, `Add Activity`, `Edit`,
`No Activity Found`, `Start by creating your first marketing activity.`,
`e-Marketing`, `Marketing Workspace`, `Welcome Back`, `Marketing Applications`,
`Aktivitas`, `Absensi`, `Riwayat`, `Konten`, `Analytics`, `Budgeting`,
`T-Office`, `e-Letter`, `e-Form`, `e-Booking`, `e-Delivery`, `e-Library`, `View Details`,
`There is nothing for now`, `Talisman`, `PT. Talisman Insurance Brokers`, `Employee Mobile Portal`,
`Preparing workspace...`, `Version 1.0`, `Login`, `Login Failed`, `Invalid email or password.`,
`Home`, `Absen`, `Lokasi`, `Profil`, `Copilot`.

## Lampiran C — Catatan implementasi per layar (ringkas)

| Layar | Jangan lupa |
|---|---|
| Dashboard | `menus` bisa kosong → tampil empty state grid; banner gagal → placeholder abu |
| QR | `MobileScanner` butuh `WidgetsFlutterBinding.ensureInitialized()` + izin; hentikan controller di `dispose()` |
| Absen | Matikan kamera saat pindah layar; kompres foto; kirim `device` dari `device_info_plus` |
| Riwayat | ISO week: minggu 1 = minggu dengan Kamis pertama; `DateFormat('dd MMM yyyy HH:mm', 'id')` |
| Activity | Format uang `NumberFormat.decimalPattern('id')`; remark `maxLines: null` |
| Profil | Query bisa mengembalikan 0 baris → tampilkan fallback dari session |
| Lokasi | `flutter_map` butuh `attribution`; jangan blokir UI saat tile error |
| T-Office | Data statis; jangan panggil API bila belum ada |
