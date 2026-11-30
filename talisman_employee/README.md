# Talisman Employee Portal — Flutter rebuild

Rebuild 1:1 of `tsun-employee-main` (PHP + MySQL + vanilla JS) as a Flutter 3.32 application,
following `../FLUTTER_REBUILD_SPEC.md` phase by phase.

| Item | Value |
|---|---|
| Package / applicationId | `employee` / `id.co.talisman.employee` |
| Flutter / Dart | 3.32.5 / 3.8.1 |
| Target | Android (primary), iOS, web (build only) |
| Font | Figtree 300–800, bundled locally (`assets/fonts`) |
| Palette | `#2F2131` plum + pure white + neutral grey (no gold) |
| Screens | 14 + splash |
| Data access | thin JSON API (`api/`) over the **existing** `tsundb` tables — no schema change |

---

## 1. Phase status

| Phase | Scope | Delivered | Verification |
|---|---|---|---|
| **0 Bootstrap** | project, folders, pubspec, fonts, theme, routing, `AppBackground` | ✅ | `flutter analyze` → 0 issues |
| **1 Design system** | `GlassCard`, `PageHeader`, `SectionHeading`, `PrimaryButton`, `SecondaryButton`, `PillBadge`, `InputGlass`, `GlassBottomNav`, `LoadingOverlay`, `EmptyState`, `AppSpinner`, `CopilotOrb`, `OfflineBanner` + kitchen-sink page (`/dev/kitchen-sink`) | ✅ | golden `kitchen_sink_390x844.png`, 320px overflow test |
| **2 Auth** | splash 2.5 s / progress 2.3 s, login, `SessionStore` (secure storage + prefs fallback), router guard, logout | ✅ | `app_smoke_test.dart` (splash → login), golden `login_390x844.png` |
| **3 Dashboard** | sticky header, offline banner, TeAM banner, Executive Menu grid (3D icons + keyword map), Global Networks slider, Connect with Us, Copilot orb, first-paint overlay | ✅ | golden `dashboard_390x844.png`, 320px overflow test |
| **4 QR** | back camera, QR-only detection, stop on scan, result card, rescan, G1 hook `POST /qr/verify` | ✅ | manual (camera); endpoint returns `NOT_FOUND` by design |
| **5 Attendance** | selfie + GPS + 100 m geofence, marketing variant with WIB time, ISO-week history, CSV export | ✅ | unit tests for geofence + history week; CSV header parity |
| **6 Marketing** | e-Marketing grid, activity list (per-user), create/edit form (18 fields, real insert) | ✅ | unit tests for CRUD + golden `activity_list_390x844.png` |
| **7 Profile / Location / Office** | approval hierarchy, OSM map with marker, 5 T-Office boards + detail | ✅ | goldens `profile_390x844.png`, `office_390x844.png` |
| **8 Backend API** | `api/index.php` + `api/lib.php`: all §6.2 routes on existing tables, HMAC bearer tokens, server-side geofence, password hash upgrade | ✅ | `php -l` clean; contract mirrored by `DemoApi` (unit-tested) |
| **9 Polish** | app icon, native splash, permissions, Android/iOS config, goldens, full test suite | ⚠️ | `flutter build bundle` OK; **APK not built — no Android SDK on this machine** |

`flutter analyze` → **No issues found**. `flutter test` → **47/47 passing**.
`flutter build bundle` and `flutter build web --release` both succeed.

---

## 2. Running the app

```bash
flutter pub get
flutter run                      # demo mode, no backend required
flutter run -d chrome            # UI preview without an Android SDK
```

### Demo mode (default)

`AppConfig.demoMode` is `true` unless overridden. `ApiClient` then serves the same
JSON contract from `DemoApi`, an in-memory mirror of the tables inventoried in §7.1
(`m_login`, `m_activity`, `absen_log`, menus, `m_mapping_disposition`). Nothing is
persisted; attendance/activity writes live until the app restarts.

**Login is per account:** the e-mail typed at the login screen decides the session —
identity, `/me`, `/profile`, activities and attendance are all scoped to it, and the
token carries that e-mail so a restart keeps the same account. Examples that work
out of the box:

| E-mail | Shown name | Seeded rows |
|---|---|---|
| `kresno@talisman.co.id` | Kresno Adi Nugroho (TSN-0192, Marketing & BD) | 3 activities, 9 attendance |
| `david.adrianus@talisman.co.id` | David Adrianus | own 3 activities + 9 attendance |
| `puji@talisman.co.id` | Puji | own 3 activities + 9 attendance |
| any other `…@…` | derived from the local part | own seeded rows |

Any password of 4+ characters is accepted in demo mode. Fields that only exist in the
real master tables (employee ID, division, approval hierarchy) stay empty for derived
accounts instead of being invented — deploy `api/` and run with `DEMO_MODE=false` to
see the real values.

### Performance profile

`AppEffects.backdropBlur` is **false** by default: glass cards, the bottom nav and the
dashboard header render as translucent gradients instead of mounting a
`BackdropFilter` per surface. That removes one full-width GPU blur pass per card and
per scroll frame; the white-canvas look is preserved. Set it to `true` in
`lib/core/theme/app_effects.dart` when capturing high-fidelity screenshots, and keep
`reduceBlur` (automatic below 3 GB RAM) for low-end devices.

A regression test asserts the dashboard mounts **zero** `BackdropFilter` and
`ImageFiltered` widgets in the default profile.

### Real backend

```bash
flutter run --dart-define=DEMO_MODE=false \
            --dart-define=API_BASE_URL=https://tsunapp.talisman.co.id/api
```

---

## 3. Deploying the PHP API (Phase 8)

1. Copy `api/` to the PHP host, e.g. `public_html/api/`.
2. `cp api/config.sample.php api/config.local.php` and fill in DB credentials + a long
   random `TSUN_TOKEN_SECRET` (do not commit this file).
3. Ensure `mod_rewrite` is enabled and `AllowOverride All` applies to `api/`.
4. Ensure `api/uploads/` is writable by PHP.
5. Smoke test:

```bash
curl -s -X POST https://host/api/auth/login \
     -H "Content-Type: application/json" \
     -d '{"email":"user@talisman.co.id","password":"..."}'
# -> {"success":true,"token":"...","user":{...}}
```

### Guarantees

* **No DDL anywhere.** `grep -r "CREATE\|ALTER\|DROP" api/` returns nothing.
* Tokens are stateless HMAC (`username + role + expiry`), so no token table.
* Geofence (100 m) is enforced server-side too, and the error carries `distance`.
* `login` accepts bcrypt values and silently upgrades the legacy plaintext value in
  `m_login.password` (G6) — the column itself is untouched.
* `POST /qr/verify` intentionally returns `404 NOT_FOUND` until G1 is decided.

---

## 4. Tests

```bash
flutter analyze
flutter test                                # 36 tests incl. 5 goldens
flutter test --update-goldens test/golden   # only after an intentional visual change
```

Goldens are rendered at 390 × 844 with the real Figtree faces loaded.

| Suite | Covers |
|---|---|
| `test/unit/geo_and_week_test.dart` | haversine distance, 100 m fence, ISO week numbers |
| `test/unit/formatters_test.dart` | `number_format`, percentages, Indonesian dates, 6-decimal coordinates |
| `test/unit/demo_api_test.dart` | login rules, geofence rejection + distance, activity CRUD, office counts, G1 404 |
| `test/unit/session_store_test.dart` | storage fallback when plugins are unavailable |
| `test/app_smoke_test.dart` | splash → login hand-over timing |
| `test/golden/*` | login, dashboard, kitchen sink, e-Marketing, activity list, profile, T-Office, plus 320px overflow checks |

---

## 5. Project layout

```text
lib/
├── main.dart / app.dart
├── core/
│   ├── config/app_config.dart          # API base, demo flag, office coordinates, geofence
│   ├── network/{api_client,demo_api,api_exception}.dart
│   ├── storage/session_store.dart
│   ├── theme/{app_colors,app_typography,app_spacing,app_shadows,app_effects,app_theme}.dart
│   ├── utils/{formatters,geo,iso_week,location_service,device_label}.dart
│   └── widgets/                        # all atoms of the design system
├── routing/app_router.dart             # go_router + auth guard
└── features/
    ├── splash, auth, dashboard, scan, attendance,
    ├── marketing, profile, location, office
    └── kitchen_sink                    # /dev/kitchen-sink component gallery
api/
├── index.php        # front controller, one route per §6.2 endpoint
├── lib.php          # db, JSON envelope, HMAC tokens, geofence, photo store
├── .htaccess        # rewrite + Authorization passthrough
└── uploads/         # attendance photos (php engine disabled)
```

---

## 6. Decisions taken where the source was silent (GAPs)

| # | Decision |
|---|---|
| G1 | QR only displays the payload; `POST /qr/verify` is wired but answers 404. No "Use" action is offered. |
| G2 | `POST /api/activities` performs the real `INSERT INTO m_activity`. |
| G3 | `m_activity` has **no owner column**, so "mine" filters on `producer = m_login.fullname`; when the producer is blank the API fills it with the signed-in fullname. No column was added. |
| G4 | Content / Analytics / Budgeting open a "Coming soon" sheet instead of 404. |
| G5 | `chart.php` (fictional numbers) is not ported. |
| G6 | Password hashes are upgraded on successful login inside the existing column. |
| G7 | DB credentials come from `config.local.php` / env vars, not from source. |
| G8 | Legacy menu links are resolved to Flutter routes; unknown ones show "Menu belum tersedia". |
| G9/G10 | The misplaced bottom-nav include and the dead JS coordinates are not ported. |

---

## 7. Known limitations (verified, not assumed)

1. **APK/AAB not produced here** — this machine has no Android SDK
   (`flutter build apk` → "No Android SDK found"). Compilation is proven by
   `flutter analyze`, `flutter build bundle` and the widget/golden suite.
2. **Pixel diff against `dashboard.php` was not measured** — no reference screenshots
   of the PHP screens are available; goldens encode the spec numbers, not a diff
   against the live page.
3. Camera, GPS and QR flows need a physical device; they are not covered by the VM
   test suite (plugins are unavailable there).
4. `demoMode` defaults to `true` so the project is explorable out of the box — switch it
   off with `--dart-define=DEMO_MODE=false` for real data.
