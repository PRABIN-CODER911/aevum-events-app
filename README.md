# AEVUM Events & Productions — Native Flutter Android App

This folder contains the real Flutter + Dart + Supabase Android codebase ready to compile into:
1. **`app-release.apk`** — for direct download & installation from your website.
2. **`app-release.aab`** — for publishing on the **Google Play Store**.

## Keep This Separate From Your Website Repository
1. Create a **new empty GitHub repository** just for the mobile app (for example, `aevum-events-app`).
2. Copy only the contents of this `flutter_app/` folder into your new folder (for example, `C:\Projects\aevum-events-app`) and push it:
   ```powershell
   git init
   git add .
   git commit -m "Initial AEVUM Flutter app"
   git branch -M main
   git remote add origin https://github.com/YOUR_USERNAME/aevum-events-app.git
   git push -u origin main
   ```
3. *(Optional, for live backend)* In `aevum-events-app` → **Settings → Secrets and variables → Actions**, add:
   - `SUPABASE_URL` — your Supabase Project URL
   - `SUPABASE_ANON_KEY` — your Supabase public Anon Key *(never add `service_role`!)*
4. Open the **Actions** tab on `aevum-events-app` → select **Build AEVUM Android APK & Play Store AAB**.
5. Download:
   - **`aevum-events-release-apk`** (`app-release.apk`) — upload to **Releases** on `aevum-events-app`, then paste that direct HTTPS download URL into `VITE_APK_DOWNLOAD_URL` on your website so visitors can download the APK without mixing the two repos.
   - **`aevum-events-play-store-aab`** (`app-release.aab`) — upload to **Google Play Console** ($25 one-time fee).

## Setting Up Supabase (Free)
1. Create a free project at `supabase.com`.
2. Open **SQL Editor** → paste and run `supabase/schema.sql` (29 normalized tables + RLS policies).
3. Under **Storage**, create two buckets:
   - `design-references` (**private**)
   - `vendor-portfolio` (**public**)

## Running Locally in Android Studio on Windows
```powershell
cd flutter_app
flutter create . --org com.aevum.events --project-name aevum_events --platforms=android
flutter pub get
flutter run --dart-define=SUPABASE_URL=YOUR_URL --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```

To build a release APK locally:
```powershell
flutter build apk --release --dart-define=SUPABASE_URL=YOUR_URL --dart-define=SUPABASE_ANON_KEY=YOUR_ANON_KEY
```
Output: `build/app/outputs/flutter-apk/app-release.apk`
