# Why Are We Here?

**Discover Islam, one question at a time. For curious minds. No pressure.**

One Flutter codebase powering the **Android & iOS reader app** first, plus the **Flutter web reader & web-only admin portal** live on **Dokploy** at `dawah.mhr.bd`. **Appwrite** is the only backend.

- Contact email: `dawah@mhr.bd`
- Facebook: https://www.facebook.com/WhyAreWeHereQuestions
- Live website: https://dawah.mhr.bd, 1 ayat published on Facebook so far, 1 approved draft ready

> **Editorial rules:** Simple English for non-Muslims worldwide. Gentle, no pressure, no sectarian arguing, no politics, no belittling. No phone, address, location, or opening hours anywhere. No depiction of Allah or any prophet anywhere. Every tafsir summary must be verified from a real source with a link, otherwise it must be honestly marked **Research pending**.

---

## Git Branch & PR Workflow

`main` is production (Dokploy deploys `main` only). **Never commit feature work directly to `main`.**

1. Pull latest `main` before starting each step: `git checkout main && git pull origin main`
2. Create a short feature branch: `git checkout -b feat/<name>` (or `fix/<name>`, `docs/<name>`)
3. Make changes, then run checks: `flutter analyze --no-fatal-infos && flutter build web --release`
4. Commit and push the feature branch, open a Pull Request to `main`, and merge only after checks pass.

---

## Design and routes

Deep green and ivory everywhere, with a drawn dawn arch and rising sun
as the motif. Fonts are bundled with the app, so there is no webfont
flash. Every page is a real URL: `/`, `/explore`, `/archive`, `/about`,
`/ayat/51-56`, `/journey`, and the web-only `/admin` reached from the
small footer link. Settings is one small icon in the top bar.

---

## Tech Stack

- **App & Web Frontend:** Flutter (Dart), single codebase targeting Android, iOS, and Web
- **Backend (only backend):** Appwrite
  - **Databases:** `ayat_entries`, `tafsir_citations`, `topics`
  - **Storage:** `ayat_photos` bucket for Facebook companion photos
  - **Auth:** Email/password with `admin` label role for the **web-only** admin portal
  - **Hosting:** Dokploy, Docker image from GitHub Actions, nginx serving the Flutter web build with SPA fallback `index.html`. Appwrite is backend only
- **Local Persistence:** `shared_preferences` for reader bookmarks & reading progress

---

## Project Structure

```text
lib/
├── config/app_config.dart             # Public identity + --dart-define Appwrite placeholders
├── theme/app_theme.dart               # Deep green and ivory palette, bundled fonts
├── models/ayat_entry.dart             # 7-step Ayat model, TafsirCitation, LessonItem
├── repositories/
│   ├── ayat_repository.dart           # SeedAyatRepository ↔ AppwriteAyatRepository
│   └── reader_state_repository.dart   # Local bookmarks & reading progress
├── services/
│   ├── appwrite_service.dart          # Client, admin label auth, Storage upload
│   └── link_helper.dart               # Safe external URL/email launcher
├── state/app_controller.dart          # ChangeNotifier for reader & admin state
├── widgets/                           # DawnLogoMark, StatusBadge, SiteFooter, AyatCard
└── screens/
    ├── app_shell.dart                 # Bottom nav (mobile) / top nav (wide web)
    ├── home_screen.dart               # Hero, Today's Ayat, 6,236 progress, 7 steps
    ├── archive_screen.dart            # Search, topic filters, Saved bookmarks
    ├── ayat_detail_screen.dart        # Exact 7 steps + Lessons from this Ayat
    ├── about_screen.dart              # 17-year journey & 5-tafsir method
    └── admin/                         # Web-only (kIsWeb gated)
        ├── admin_gate_screen.dart     # Appwrite Auth + admin label gate
        └── admin_editor_screen.dart   # Full 7-step CRUD + photo upload
assets/
├── images/dawn-night-sky.jpg          # Abstract dawn/night-sky hero artwork
└── seed/
    ├── index.json                     # Seed manifest (only 51:56 and 52:35)
    ├── 51-56.json                     # Published & pinned on Facebook
    ├── 52-35.json                     # Approved draft for 28 Dec 2026
    └── template.json                  # Copy-paste template for new entries
appwrite/
└── collections.json                   # Database schema, indexes, permissions and bucket
.env.example                           # Placeholder environment variable names (NO secrets)
```

---

## Run Locally (Local Seed Mode, No Appwrite Needed)

The app renders out of the box with the two real seed entries (`51:56` and `52:35`).

```bash
flutter pub get
flutter analyze
flutter test

# Mobile (Android / iOS emulator or device)
flutter run

# Web preview
flutter run -d chrome
```

Or build the web bundle:

```bash
flutter build web --release
```

---

## Connect to Appwrite (Clean Switch from Seed Data)

No secrets or API keys are committed in this repository. `AppConfig.useAppwrite` automatically switches from `SeedAyatRepository` to `AppwriteAyatRepository` when **both** `APPWRITE_ENDPOINT` and `APPWRITE_PROJECT_ID` are passed via `--dart-define`:

```bash
flutter run -d chrome \
  --dart-define=APPWRITE_ENDPOINT=https://<REGION>.cloud.appwrite.io/v1 \
  --dart-define=APPWRITE_PROJECT_ID=<YOUR_DAWAH_PROJECT_ID> \
  --dart-define=APPWRITE_DATABASE_ID=dawah_db \
  --dart-define=APPWRITE_AYAT_COLLECTION_ID=ayat_entries \
  --dart-define=APPWRITE_TAFSIR_COLLECTION_ID=tafsir_citations \
  --dart-define=APPWRITE_TOPICS_COLLECTION_ID=topics \
  --dart-define=APPWRITE_BUCKET_ID=ayat_photos \
  --dart-define=APPWRITE_ADMIN_LABEL=admin
```

---

## Appwrite Setup (Schema & Permissions)

Full machine-readable schema is in [`appwrite/collections.json`](appwrite/collections.json).

1. **Create Database:** `dawah_db`
2. **Create Collections:**
   - `ayat_entries`, Document ID = `slug` (e.g. `51-56`). Public `read("any")` for published/approved entries; `create`/`update`/`delete` restricted to `label:admin`.
   - `tafsir_citations`, Linked by `ayatSlug` (`sortOrder` 1-5). Same permissions.
   - `topics`, Unique `slug` and `name`. Public read, `label:admin` write.
3. **Create Storage Bucket:** `ayat_photos`
   - Allowed extensions: `jpg`, `jpeg`, `png`, `webp` (max 5 MB)
   - Permissions: `read("any")`, `create`/`update`/`delete` for `label:admin`.
4. **Configure Admin Auth Role:**
   - In Appwrite Console → **Auth** → create the owner's account.
   - Add the label `admin` to that user account.
   - Only users carrying the `admin` label can access the **web-only** `/admin` editor portal. On Android/iOS builds, the admin UI is completely hidden and hard-guarded with `kIsWeb`.
5. **Register Platforms:**
   - Add Web platform (`dawah.mhr.bd` and local dev origin).
   - Add Android package name `bd.mhr.why_are_we_here` and iOS bundle ID `bd.mhr.whyAreWeHere`.

---

## Deployment, Dokploy

The website is live at https://dawah.mhr.bd on Dokploy.

- Push to `main` only through a pull request. GitHub Actions then builds
  one Docker image at a time and pushes `ghcr.io/mhcybroot/dawah:latest`.
- Dokploy runs that image, container port 80, and serves the Flutter web
  build through nginx. Redeploy the Dokploy app to pull the newest image.
- Appwrite settings are build time `--dart-define` values in the
  `Dockerfile`. No private API key is needed by the reader app or website,
  and no secret belongs in this repository.
- After a redeploy, open https://dawah.mhr.bd and check the published
  count still matches Facebook before calling the step done.

---

## Adding the Next Daily Ayat

### Option A, Via Web Admin Portal (Once Appwrite is Connected)
1. Open the web build and visit `/admin` (or the small **Admin** link in the footer). Admin is never in the public top navigation.
2. Sign in with your Appwrite account carrying the `admin` label.
3. Click **New ayat entry**, fill in all 7 steps, all 5 tafsir citations (honestly marking any unverified tafsir as **Research pending**), **3-5 short Lessons from this Ayat** drawn strictly from the verified tafsirs, optional photo upload, and Facebook post URL.
4. Click **Save to Appwrite**.

### Option B, Adding a Local Seed Entry
1. Copy `assets/seed/template.json` to `assets/seed/<surah>-<ayah>.json`.
2. Fill in every field including `revelationOrder` (or `null` for thematic opening posts), all 5 entries in `step4Tafsirs`, and 3-5 bullets in `lessons` (`{ "text": "...", "sourceTafsirs": "..." }`).
3. Register the new path in both `assets/seed/index.json` and `pubspec.yaml` (`flutter.assets`).
4. Run `flutter test` and verify the page renders cleanly.

---

## Seeded Entries

| Entry | Topic | Status | Verified Tafsirs |
| --- | --- | --- | --- |
| `51:56` (Adh-Dhariyat) | Purpose of Life | Published & Pinned on Facebook | 5 of 5 verified |
| `52:35` (At-Tur) | Who Created You? | Approved Draft · 28 Dec 2026 | 4 of 5 verified (*Maariful Quran* honestly marked Research pending) |

Both entries are thematic opening posts ahead of the chronological revelation-order sequence starting at **Al-Alaq 96:1** (after 7 thematic opening posts).
