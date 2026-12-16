# Book Distribution

A production-quality Flutter mobile app (Android-first, iOS-ready) for managing sankirtan book distribution in an ISKCON temple community.

- **Languages:** Hindi (default) & English (switchable in Settings)
- **Theme:** Light mode only (warm cream `#FFF3E3`, parchment `#FFFAF2`, gold `#E4A11B`, saffron-brown `#A85A16`)
- **Timezone:** `Asia/Kolkata` (IST)
- **Application ID:** `org.iskcon.sankirtan.book_distribution`
- **Version:** `1.0.0+1` (Android minSdk 21+)

---

## 1. Setup & Firebase Configuration

1. **Install dependencies:**
   ```bash
   flutter pub get
   flutter gen-l10n
   ```
2. **Link your Firebase project:**
   ```bash
   dart pub global activate flutterfire_cli
   firebase login
   flutterfire configure
   ```
   Uncomment `options: DefaultFirebaseOptions.currentPlatform` in `lib/core/firebase/firebase_init.dart` after `lib/firebase_options.dart` is generated.
3. **Enable Phone Authentication:**
   - In Firebase Console → **Authentication → Sign-in method**, enable **Phone**.
4. **Add SHA-1 and SHA-256 fingerprints** (required for Phone OTP on Android):
   ```bash
   # Debug SHA-1 / SHA-256
   cd android && ./gradlew signingReport && cd ..

   # Release keystore SHA-1 / SHA-256
   keytool -list -v -keystore android/upload-keystore.jks -alias upload
   ```
   Add both SHA-1 and SHA-256 in **Firebase Console → Project Settings → Your Apps → Android app**, then re-download `google-services.json` (or re-run `flutterfire configure`).
5. **Deploy Firestore rules & composite indexes:**
   ```bash
   firebase deploy --only firestore:rules,firestore:indexes
   ```
6. **Deploy Cloud Functions** (for announcement push notifications & 8 AM / 8 PM IST reminders — requires **Firebase Blaze** plan):
   ```bash
   cd functions && npm install && cd ..
   firebase deploy --only functions
   ```

---

## 2. Running & Testing

```bash
flutter analyze
flutter test
flutter run
```

---

## 3. Release Signing (Android)

Never commit `android/key.properties` or `*.jks` / `*.keystore` files (already excluded in `.gitignore`).

1. **Generate an upload keystore:**
   ```bash
   keytool -genkey -v -keystore android/upload-keystore.jks \
     -keyalg RSA -keysize 2048 -validity 10000 -alias upload
   ```
2. **Create `android/key.properties`** from `android/key.properties.example`:
   ```bash
   cp android/key.properties.example android/key.properties
   ```
   Edit `android/key.properties` with your `storePassword`, `keyPassword`, `keyAlias=upload`, and `storeFile=../upload-keystore.jks`.

---

## 4. Building Signed Release APK & AAB

- **Signed Release APK** (for direct sharing on WhatsApp or Google Drive):
  ```bash
  flutter build apk --release
  ```
  Output: `build/app/outputs/flutter-apk/app-release.apk`

- **Signed Release App Bundle (AAB)** (for Google Play):
  ```bash
  flutter build appbundle --release
  ```
  Output: `build/app/outputs/bundle/release/app-release.aab`

### Installing the APK on Devotees' Phones
1. Send `app-release.apk` via WhatsApp or upload to Google Drive and share the link.
2. On the devotee's Android phone, tap the downloaded `.apk` file.
3. If prompted, tap **Settings → Allow from this source** (Install unknown apps) for WhatsApp/Drive/Files.
4. Tap **Install** and then **Open**.

---

## 5. Distribution Channels

### Firebase App Distribution (for Testers)
1. In Firebase Console → **Release & Monitor → App Distribution**, click **Get started** and create a tester group (e.g., `temple-testers`).
2. Add testers' email addresses.
3. Upload `build/app/outputs/flutter-apk/app-release.apk` via Console or CLI:
   ```bash
   firebase appdistribution:distribute build/app/outputs/flutter-apk/app-release.apk \
     --app <YOUR_FIREBASE_ANDROID_APP_ID> \
     --groups "temple-testers" \
     --release-notes "Initial release 1.0.0"
   ```
4. Testers open the email invite, install the App Tester app, and download the build.

### Google Play Internal Testing
1. Open [Google Play Console](https://play.google.com/console) and create your app (`Book Distribution`).
2. Go to **Testing → Internal testing → Create new release**.
3. Upload `build/app/outputs/bundle/release/app-release.aab`.
4. Add release notes, save, and click **Review release → Start rollout to Internal testing**.
5. Under the **Testers** tab, create an email list, add devotees, and share the **Copy link** opt-in URL.

---

## 6. Roles, Centres & Catalog

- **Roles:**
  - `devotee`: Logs daily entries, views My Entries, Leaderboard, and Inbox.
  - `teamLeader`: Same as devotee, plus read-only Team Issues and Team Entry Review.
  - `admin`: Full centre management (Stock, Issue/Return, Devotees & Teams, Entry Review, Reports, Marathons, Announcements, Settings).
- **Creating a new centre & its admin:**
  1. Sign in with Phone OTP on the first-time profile screen.
  2. Choose **Create a new centre**, enter your full name and the centre name.
  3. You automatically become the centre's `admin` and a 6-character centre code is generated. Share that code from **Devotees → Share Invite** so other devotees can join as `devotee`.
- **Updating the catalog:**
  - Edit `lib/features/sankirtan/data/catalog_seed.dart` with any new titles/codes (keep deterministic IDs), then tap **Load catalog** on the Admin Home tab (idempotent merge).

---

## 7. First Week Rollout Plan

- **Day 1 (Setup):** Link Firebase, deploy rules/indexes, create the centre as Admin, tap **Load catalog**, and receive initial book stock in the **Stock** tab.
- **Day 2 (Core Team):** Invite 2–3 Team Leaders using the 6-character centre code, promote them in **Devotees**, and test **Issue / Return** + **Entry Review**.
- **Day 3–4 (Pilot Group):** Share the APK (or Play Internal Testing link) with 5–10 active devotees; help them log their first entry in Hindi/English.
- **Day 5–7 (Full Temple Rollout):** Share the invite in the temple sankirtan WhatsApp group, announce the schedule via **Inbox**, and start posting the two daily WhatsApp reports from the **Reports** tab every morning.
