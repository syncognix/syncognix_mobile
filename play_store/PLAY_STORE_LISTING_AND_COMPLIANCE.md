# Syncognix — Google Play Store Listing, Compliance & Release Guide

> **Important:** Do not submit or publish to Google Play until every item in [Section 7: Pre-Submission Owner Checklist](#7-pre-submission-owner-checklist) is completed and verified.

---

## 1. Store Listing Copy

- **App Name (max 30 chars):** `Syncognix` (9 chars)
- **Package Name (Application ID — permanent):** `com.syncognix.mobile`
- **Default Language:** English (United States) — `en-US`
- **App or Game:** App
- **Free or Paid:** Free
- **Primary Category:** `Business`
- **Recommended Play Console Tags (up to 5):**
  1. `Business`
  2. `Productivity`
  3. `Project management`
  4. `Marketing`
  5. `Design`

### Short Description (max 80 chars — 79 chars)
```text
Fixed-scope web, app, AI & cloud packages with SyncPulse AI and Client Portal.
```

### Full Description (max 4,000 chars)
*(See `play_store/APP_STORE_AND_PLAY_STORE_SEO.md` for the full V1.5 keyword-optimized Google Play & Apple App Store copy — zero hard-coded service counts, highlighting SyncPulse AI & native Google Play Billing.)*

### Search Keywords (Internal Reference / ASO)
`Syncognix, digital agency, client portal, project management, web development, app development, branding, SEO, digital marketing, project brief, business services`

---

## 2. Store Contact Details & Verified URLs

| Field | Value | Live Verification |
|---|---|---|
| **Website** | `https://syncognix.com` | Verified `HTTP 200` |
| **Privacy Policy URL** | `https://syncognix.com/privacy` | Verified `HTTP 200` |
| **Terms of Service URL** | `https://syncognix.com/terms` | Verified `HTTP 200` |
| **Support Email** | `support@syncognix.com` | Configured in `AppConfig.supportEmail` |
| **General Contact Email** | `contact@syncognix.com` | Configured in `AppConfig.contactEmail` |
| **Support Phone** | `+1 (307) 445-3735` | Configured in `AppConfig.phoneNumber` |
| **Web Account Deletion URL** | `https://syncognix.com/delete-account` | Dedicated public deletion page + web form + retention breakdown |

---

## 3. Graphic Assets & Screenshot Capture Guide

### Ready-to-Upload Graphics (Generated & Verified)

| Asset | File Path | Verified Dimensions & Format | Play Console Spec |
|---|---|---|---|
| **App Icon (Hi-Res)** | `play_store/graphics/app_icon_512x512.png` | `512 × 512 px`, PNG RGB, `14.9 KB` | `512 × 512 px`, PNG, ≤ 1024 KB |
| **Feature Graphic** | `play_store/graphics/feature_graphic_1024x500.png` | `1024 × 500 px`, PNG RGB, `95.5 KB` | `1024 × 500 px`, PNG/JPG, ≤ 15 MB |

### Required Screenshots (Owner Capture Checklist)
Google Play requires **real app screenshots** captured from the installed release build (no stock mockups showing features that do not exist in the app).

- **Phone Screenshots (Mandatory: 2 to 8 PNG/JPG, 16:9 or 9:16, min 320 px, max 3840 px — recommended `1080 × 2400`):**
  1. `01_home.png` — Home screen (dark theme, SyncPulse Hero 3 kinetic stack + Liquid Glass nav)
  2. `02_services_catalog.png` — Services marketplace showing search, Popular Pro cards & visual disciplines
  3. `03_service_detail.png` — Service detail page showing deliverables and scope
  4. `04_project_brief.png` — 5-Step Project Brief wizard
  5. `05_portal_overview.png` — Client Portal dashboard (using demo client data, no real client PII!)
  6. `06_portal_documents.png` — Client Portal Documents / Billing screen (demo data only)
  7. `07_account_light_mode.png` — Account / Settings screen (optional light theme showcase)
- **7-inch & 10-inch Tablet Screenshots (Recommended for large-screen eligibility: 1 to 8 PNG/JPG, e.g., `1200 × 1920` or `1600 × 2560`):**
  1. `tablet_01_home.png` — Wide top navigation bar + responsive grid
  2. `tablet_02_services.png` — Multi-column Services catalog
  3. `tablet_03_portal.png` — Client Portal overview (demo data only)

> **Privacy Reminder:** Capture all portal screenshots using a dedicated **demo account** containing synthetic project/invoice data — never capture real customer names, emails, or financial records.

---

## 4. Google Play Console Declarations & Policy Mapping

### 4.1 Data Safety Questionnaire

- **Does your app collect or share any of the required user data types?** `Yes`
- **Is all of the user data collected by your app encrypted in transit?** `Yes` (HTTPS/TLS enforced; `android:usesCleartextTraffic="false"` in release manifest)
- **Do you provide a way for users to request that their data is deleted?** `Yes` (In-app **Account → Delete Account & Data** + email to `support@syncognix.com` + web link on Privacy Policy page)
- **Does your app share user data with third parties for advertising or data brokers?** `No`

| Data Category | Data Type | Collected | Shared | Purpose | Required or Optional |
|---|---|---|---|---|---|
| **Personal info** | Name | Yes | No | App functionality, Account management, Customer support | Optional (required for contact/briefs & profile) |
| **Personal info** | Email address | Yes | No | App functionality, Account management, Customer support | Required for sign-in, contact, newsletter, briefs |
| **Personal info** | Phone number | Yes | No | Customer support, App functionality | Optional (profile / contact / project brief) |
| **Personal info** | User IDs | Yes | No | App functionality, Account management | Required (Better Auth UUID) |
| **Personal info** | Other info (Company / Job Title) | Yes | No | App functionality, Account management | Optional |
| **Files and docs** | Files and docs | Yes | No | App functionality (Client Portal document upload/download) | Optional (user-initiated via Android SAF picker) |
| **Messages** | Other in-app messages | Yes | No | Customer support, App functionality (support tickets, contact inquiries, project briefs) | Optional (user-initiated) |
| **Financial info** | Purchase history / Invoice records | Displayed from backend (no in-app card entry) | No | App functionality (Client Portal billing view) | Account-linked |

- **Data NOT Collected:** Precise/approximate location, contacts, photos/videos automatically scanned, camera/microphone recordings, SMS/call logs, health/fitness, advertising ID, third-party analytics/crash trackers.
- **Note on Biometric Auth:** `local_auth` uses Android's system BiometricPrompt exclusively on-device; Syncognix never accesses, receives, or stores raw biometric templates.

### 4.2 Account Deletion Policy (Mandatory for Apps Supporting Account Creation)
- **In-App Deletion Flow Implemented:** Signed-in clients can navigate to **Account → Delete Account & Data**, confirm in a warning dialog, and permanently delete their account and associated data immediately via `DELETE https://syncognix.com/api/mobile/auth/account` (removing Better Auth identity rows and retiring their Hostinger MySQL profile).
- **Web Deletion Link Required by Google Play:** Use `https://syncognix.com/delete-account` in Google Play Console's Data Safety form (explains in-app deletion steps, provides a live web deletion request form for both full-account and partial-data removal, and discloses what is deleted immediately vs. legally retained invoices/backups).

### 4.3 Content Rating (IARC) Preparation
- **Violence / Sexual Content / Profanity / Controlled Substances / Gambling:** `No` to all.
- **User-to-User Interaction:** `No` public social feed or unmoderated user-to-user chat (private client-to-Syncognix support tickets only).
- **Sharing User Location:** `No`.
- **In-App Digital Purchases:** `Yes` (Native **Google Play Billing** via `in_app_purchase` / `com.android.vending.BILLING`).
- **Expected Rating:** `Everyone` (ESRB) / `PEGI 3` / `USK 0`.

### 4.4 Target Audience & Ads
- **Target Age Group:** `18 and over` (Business owners, executives, and enterprise clients; NOT directed at children).
- **Ads Declaration:** `No, my app does not contain ads.`
- **News App / Government App / Financial Features / Health App:** `No` to all.

### 4.5 Google Play Billing Compliance
- All in-app purchases and recurring subscriptions inside Syncognix V1.5 use **native Google Play Billing** (`com.android.vending.BILLING`). No third-party external checkout links (such as Whop) exist inside the app.
- Activate your SKUs in **Google Play Console → Monetize → Products / Subscriptions** (see `play_store/APP_STORE_AND_PLAY_STORE_SEO.md` Section 7).

### 4.6 App Access (Reviewer Instructions)
Because the Client Portal requires authentication, Google Play Console's **App Access** section requires selecting **"All or some functionality is restricted"** and providing working demo credentials:
- **Instruction Name:** `Client Portal Demo Account`
- **Username / Email:** `demo@syncognix.com`
- **Password:** `<Enter your current demo@syncognix.com password directly in Play Console — never commit passwords to Git>`
- **Instructions for Reviewers:**
  ```text
  1. Launch the app and browse the public Home, SyncPulse AI drawer, Services marketplace, Plans, About, and Project Brief screens without signing in.
  2. Tap the "Portal" tab (or Sign In) and log in with demo@syncognix.com and the provided password to review Overview, Projects, Documents, Billing, Support Tickets, and Account settings.
  3. Please avoid deleting the shared demo account during automated review; Account → Delete Account & Data is available for user-initiated deletion verification.
  ```

### 4.7 V1.5 Release Notes (`en-US`, max 500 chars)
```text
Welcome to Syncognix V1.5:
• Introducing SyncPulse AI — instant scope matching & 24/7 studio guidance via our new right-side drawer.
• True translucent Liquid Glass navigation with fluid spring motion.
• Upgraded marketplace discovery with interactive Starter / Growth / Scale package tabs.
• Native Google Play Billing checkout & subscription management.
• Faster, leaner app size & dark/light polish.
```

### 4.8 Permissions & Third-Party SDK Summary
Verified from `AndroidManifest.xml`:
- `android.permission.INTERNET` — Syncognix Hostinger MySQL HTTPS API, auth, and web links.
- `android.permission.ACCESS_NETWORK_STATE` — Connectivity checks.
- `android.permission.USE_BIOMETRIC` / `USE_FINGERPRINT` — Optional user-enabled biometric portal lock via `local_auth`.
- `com.android.vending.BILLING` — Native Google Play Billing in-app purchases & subscriptions.
- `com.syncognix.mobile.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` — Standard AndroidX runtime receiver protection.
- **No broad storage (`READ_EXTERNAL_STORAGE` / `MANAGE_EXTERNAL_STORAGE`), photo/media, camera, microphone, contacts, or location permissions are requested.** File picking uses Android's Storage Access Framework (`file_picker`).

**Bundled Flutter Dependencies:**
`flutter_riverpod`, `go_router`, `http`, `google_fonts`, `flutter_svg`, `in_app_purchase`, `url_launcher`, `file_picker`, `local_auth`, `shared_preferences`.

---

## 5. Production Signing Key & Backup Instructions

- **Upload Keystore Location (outside Git repository):**
  `/Applications/ServBay/www/Github/.signing/syncognix-upload-keystore.jks`
- **Keystore Type:** `PKCS12` (`RSA 2048-bit`)
- **Key Alias:** `syncognix-upload`
- **Certificate DN:** `CN=Syncognix, OU=Mobile Engineering, O=Syncognix, L=Sheridan, ST=Wyoming, C=US`
- **Validity:** Valid until `2054-04-24` (10,000 days)
- **Public SHA-1 Fingerprint:** `A2:F3:72:06:24:AA:5F:C2:A0:58:A6:B5:F5:6F:4C:B4:B5:F4:DC:98`
- **Public SHA-256 Fingerprint:** `9B:C0:6B:C8:9A:2D:41:CF:80:06:C6:14:76:4A:31:4D:01:AB:27:8D:6C:AA:34:22:E8:6D:03:B4:37:9D:2D:8E`
- **Local Gradle Signing Config (gitignored):** `android/key.properties` (template committed at `android/key.properties.example`).

### Mandatory Key Backup Actions
1. **Back up the keystore file** (`/Applications/ServBay/www/Github/.signing/syncognix-upload-keystore.jks`) to at least **two secure, offline/encrypted locations** (e.g., company password manager attachment + encrypted offline drive).
2. **Store the passwords** from your local `android/key.properties` (`storePassword`, `keyPassword`, `keyAlias`) in your team's password manager — **never commit `android/key.properties` or `.jks` files to Git, Slack, or email**.
3. **Enroll in Play App Signing** when creating the app in Google Play Console (enabled by default for new `.aab` uploads). Google manages the final app signing key and treats this keystore as your **Upload Key**, allowing controlled key reset if ever lost.
4. **Update Android App Links (if enabling verified HTTPS deep links later):** Add the **Play App Signing** SHA-256 certificate fingerprint from Play Console (*Setup → App signing*) to `https://syncognix.com/.well-known/assetlinks.json`.

---

## 6. Verified Release Build Artifacts

| Artifact | Path | Size | SHA-256 | Signature Status |
|---|---|---|---|---|
| **Google Play Bundle (`.aab`)** | `build/app/outputs/bundle/release/app-release.aab` | `58,892,148 bytes` (`56.2 MiB` / `58.9 MB`, includes `SYMBOL_TABLE` for all 3 ABIs; Google Play serves ~18–20 MB per device) | `42ECF70AAADFC9AA662CDA2471C654B2E8D22308BB38389D1535D18EEEECE43F` | `jarsigner -verify`: **jar verified** (`CN=Syncognix`) |

- **Package:** `com.syncognix.mobile` | **Version:** `1.5.0` (`versionCode = 2`)
- **SDK Compatibility:** `minSdkVersion = 29` (Android 10) | `targetSdkVersion = 36` (Android 16) | `compileSdkVersion = 36`
- **ABIs Included:** `arm64-v8a`, `armeabi-v7a`, `x86_64`

---

## 7. Pre-Submission Owner Checklist

- [x] **Hostinger MySQL + Mobile API Ready:** `database/schema.sql`, `database/auth-schema.sql`, and `/api/mobile/*` routes configured on `syncognix` Next.js codebase (`u420301099_syncognix`).
- [ ] **Deploy Web Backend & Seed Demo Reviewer:** Deploy updated `syncognix` web repo to Hostinger and run `DEMO_REVIEWER_PASSWORD="..." node scripts/seed-play-reviewer.mjs` against `u420301099_syncognix`.
- [x] **Verify & Back Up Production Upload Keystore:** Verified signed `.aab`/`.apk` (`CN=Syncognix`) and backed up keystore + credentials offline.
- [x] **Publish Web Account Deletion Page Live:** Added dedicated `https://syncognix.com/delete-account` page with in-app instructions, web request form, and data deletion/retention disclosures.
- [ ] **Capture Real Store Screenshots:** Capture 2–8 phone screenshots (and optional 7"/10" tablet screenshots) from the installed release build using `demo@syncognix.com`.
- [ ] **Enter Listing, Graphics & Policy Forms in Play Console:** Copy all verified text, upload graphics/screenshots, and complete App Content (Privacy Policy, Data Safety, IARC, Target Audience, Ads, App Access).
- [ ] **Upload to Internal Testing First:** Upload `build/app/outputs/bundle/release/app-release.aab` to **Internal Testing** and review Google Play's automated Pre-Launch Report across real Android 10–16 devices before submitting to Production.
