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

### Short Description (max 80 chars — 78 chars)
```text
Explore 146 digital services, submit project briefs, and manage your projects.
```

### Full Description (max 4,000 chars — ~1,750 chars)
```text
Syncognix is the official mobile companion for Syncognix LLC — designed for businesses exploring digital services and existing clients managing active engagements on the go.

EXPLORE SERVICES & PLANS
• Browse 146 digital services across 11 specialized categories, including web and mobile engineering, branding and design, SEO, paid advertising, content systems, automation, and consulting.
• Search and filter services, inspect deliverables and scope details, and compare starter offers and monthly plans.
• Submit a structured 5-step Project Brief or contact the Syncognix team directly from the app.

CLIENT PORTAL (FOR REGISTERED CLIENTS)
• Project Overview: Track active projects, milestones, task status, and weekly briefings in one place.
• Documents & Deliverables: Upload project assets from your device and download shared client deliverables securely through private signed links.
• Billing & Subscriptions: Review invoices, payment status, and active subscription summaries.
• Direct Support: Open and monitor support tickets directly with the Syncognix team.
• Account Controls: Update your profile, change your password, switch between dark and light themes, enable optional biometric app lock on supported devices, and request or complete permanent account and data deletion from within the app.

SECURITY & PRIVACY
• Encrypted HTTPS communication for all requests.
• Row-level access controls ensure signed-in clients can only view their own projects, documents, invoices, and tickets.
• No third-party advertisements or ad tracking.

Need assistance? Contact support@syncognix.com or visit https://syncognix.com.
```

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
| **Web Account Deletion URL** | `https://syncognix.com/privacy` *(recommended: add a dedicated `#account-deletion` anchor or `/delete-account` page explaining how users delete their account and data)* | Owner action required before submission |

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
  1. `01_home.png` — Home screen (dark theme, hero + quick stats + featured categories)
  2. `02_services_catalog.png` — Services screen showing search + 11 categories (146 services)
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
| **Personal info** | User IDs | Yes | No | App functionality, Account management | Required (Supabase Auth UUID) |
| **Personal info** | Other info (Company / Job Title) | Yes | No | App functionality, Account management | Optional |
| **Files and docs** | Files and docs | Yes | No | App functionality (Client Portal document upload/download) | Optional (user-initiated via Android SAF picker) |
| **Messages** | Other in-app messages | Yes | No | Customer support, App functionality (support tickets, contact inquiries, project briefs) | Optional (user-initiated) |
| **Financial info** | Purchase history / Invoice records | Displayed from backend (no in-app card entry) | No | App functionality (Client Portal billing view) | Account-linked |

- **Data NOT Collected:** Precise/approximate location, contacts, photos/videos automatically scanned, camera/microphone recordings, SMS/call logs, health/fitness, advertising ID, third-party analytics/crash trackers.
- **Note on Biometric Auth:** `local_auth` uses Android's system BiometricPrompt exclusively on-device; Syncognix never accesses, receives, or stores raw biometric templates.

### 4.2 Account Deletion Policy (Mandatory for Apps Supporting Account Creation)
- **In-App Deletion Flow Implemented:** Signed-in clients can navigate to **Portal → Account → Delete Account & Data**, confirm in a warning dialog, and permanently delete their account and associated data.
  - When the updated `supabase/schema.sql` (`public.delete_own_account()` RPC) is applied in Supabase, deletion executes immediately in-app, removing the user's files in `client-documents`, cascading database records, and deleting the `auth.users` account.
  - Until the SQL migration is executed, the app safely falls back to filing a high-priority authenticated `Account Deletion Request` ticket, clearing local preferences, and signing the user out.
- **Web Deletion Link Required by Google Play:** Google Play Console's Data Safety form requires a public web URL where users can request account deletion outside the app. Ensure `https://syncognix.com/privacy` (or a dedicated `https://syncognix.com/delete-account` page) clearly explains how to delete an account and what data is deleted vs. retained (e.g., statutory billing records if applicable).

### 4.3 Content Rating (IARC) Preparation
- **Violence / Sexual Content / Profanity / Controlled Substances / Gambling:** `No` to all.
- **User-to-User Interaction:** `No` public social feed or unmoderated user-to-user chat (private client-to-Syncognix support tickets only).
- **Sharing User Location:** `No`.
- **In-App Digital Purchases:** `No`.
- **Expected Rating:** `Everyone` (ESRB) / `PEGI 3` / `USK 0`.

### 4.4 Target Audience & Ads
- **Target Age Group:** `18 and over` (Business owners, executives, and enterprise clients; NOT directed at children).
- **Ads Declaration:** `No, my app does not contain ads.`
- **News App / Government App / Financial Features / Health App:** `No` to all.

### 4.5 Google Play Payments Policy (External B2B Services)
- Syncognix does **not** unlock digital-only in-app content via external checkout. All plans, retainers, and invoices shown in the app correspond to **real-world B2B agency, engineering, design, and consulting services** delivered outside the Android app.
- If prompted during review, explain clearly: *"Syncognix LLC provides custom B2B software engineering, design, and marketing consulting services delivered offline/outside the app. The Client Portal displays real-world project invoices and subscription agreements for existing agency clients."*

### 4.6 App Access (Reviewer Instructions)
Because the Client Portal requires authentication, Google Play Console's **App Access** section requires selecting **"All or some functionality is restricted"** and providing working demo credentials:
- **Instruction Name:** `Client Portal Demo Account`
- **Username / Email:** `<OWNER: Create demo@syncognix.com in Supabase Auth>`
- **Password:** `<OWNER: Set strong demo password and seed 1 sample project, milestone, document, invoice, and ticket>`
- **Instructions for Reviewers:**
  ```text
  1. Launch the app and browse the public Home, Services (146 items), Plans, About, and Project Brief screens without signing in.
  2. Tap the "Portal" tab (or Sign In) and log in with the provided demo credentials to test Overview, Projects, Documents, Billing, Support Tickets, and Account settings.
  3. Please avoid deleting the shared demo account during automated review, or note that Account → Delete Account & Data is available for user-initiated deletion testing.
  ```

### 4.7 Permissions & Third-Party SDK Summary
Verified from `aapt2 dump badging` on the compiled release APK:
- `android.permission.INTERNET` — Supabase API, auth, and HTTPS web links.
- `android.permission.ACCESS_NETWORK_STATE` — Connectivity checks.
- `android.permission.USE_BIOMETRIC` / `USE_FINGERPRINT` — Optional user-enabled biometric portal lock via `local_auth`.
- `com.syncognix.mobile.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` — Standard AndroidX runtime receiver protection.
- **No broad storage (`READ_EXTERNAL_STORAGE` / `MANAGE_EXTERNAL_STORAGE`), photo/media, camera, microphone, contacts, or location permissions are requested.** File picking uses Android's Storage Access Framework (`file_picker`).

**Bundled Flutter Dependencies:**
`flutter_riverpod`, `go_router`, `supabase_flutter`, `google_fonts`, `flutter_svg`, `lucide_icons_flutter`, `url_launcher`, `file_picker`, `local_auth`, `shared_preferences`, `intl`, `app_links` (transitive via `supabase_flutter`).

---

## 5. Production Signing Key & Backup Instructions

- **Upload Keystore Location (outside Git repository):**
  `D:\Syncognix\Mobile Apps\.signing\syncognix-upload-keystore.jks`
- **Keystore Type:** `PKCS12` (`RSA 2048-bit`)
- **Key Alias:** `syncognix-upload`
- **Certificate DN:** `CN=Syncognix, OU=Mobile Engineering, O=Syncognix, L=Sheridan, ST=Wyoming, C=US`
- **Validity:** Valid until `2054-04-24` (10,000 days)
- **Public SHA-1 Fingerprint:** `E3:12:1D:6B:BF:0A:3B:22:0C:9F:5A:3A:F8:0D:94:CA:51:5C:F6:C1`
- **Public SHA-256 Fingerprint:** `59:44:35:C5:50:30:55:65:4A:28:F7:CE:9E:02:3C:8C:7C:93:31:F4:E1:9C:AF:82:FB:84:25:A8:57:5D:0A:FA`
- **Local Gradle Signing Config (gitignored):** `android/key.properties` (template committed at `android/key.properties.example`).

### Mandatory Key Backup Actions
1. **Back up the keystore file** (`D:\Syncognix\Mobile Apps\.signing\syncognix-upload-keystore.jks`) to at least **two secure, offline/encrypted locations** (e.g., company password manager attachment + encrypted offline drive).
2. **Store the passwords** from your local `android/key.properties` (`storePassword`, `keyPassword`, `keyAlias`) in your team's password manager — **never commit `android/key.properties` or `.jks` files to Git, Slack, or email**.
3. **Enroll in Play App Signing** when creating the app in Google Play Console (enabled by default for new `.aab` uploads). Google manages the final app signing key and treats this keystore as your **Upload Key**, allowing controlled key reset if ever lost.
4. **Update Android App Links (if enabling verified HTTPS deep links later):** Add the **Play App Signing** SHA-256 certificate fingerprint from Play Console (*Setup → App signing*) to `https://syncognix.com/.well-known/assetlinks.json`.

---

## 6. Verified Release Build Artifacts

| Artifact | Path | Size | SHA-256 | Signature Status |
|---|---|---|---|---|
| **Google Play Bundle (`.aab`)** | `build/app/outputs/bundle/release/app-release.aab` | `55,909,027 bytes` (`53.3 MB`) | `1E08BCF105232B37534D174A7B66CE6BB24A475BF1540F6F52264D72245D8901` | `jarsigner -verify`: **jar verified** (`CN=Syncognix`) |
| **Signed Release APK (`.apk`)** | `build/app/outputs/flutter-apk/app-release.apk` | `57,489,250 bytes` (`54.8 MB`) | `0991D9BCCC7308B86F1A5D43EDEFC452D2C63D13949C77FF0CBECB06467D9B7A` | `apksigner verify`: **Verifies (v2)** (`CN=Syncognix`) |

- **Package:** `com.syncognix.mobile` | **Version:** `1.0.0` (`versionCode = 1`)
- **SDK Compatibility:** `minSdkVersion = 29` (Android 10) | `targetSdkVersion = 36` (Android 16) | `compileSdkVersion = 36`
- **ABIs Included:** `arm64-v8a`, `armeabi-v7a`, `x86_64`

---

## 7. Pre-Submission Owner Checklist

Complete each step before promoting to Google Play Production:

- [ ] **Run SQL Migration in Supabase:** Execute the updated `supabase/schema.sql` (specifically the `public.delete_own_account()` function) in the Supabase SQL Editor so in-app account deletion deletes `auth.users` and `client-documents` files immediately.
- [ ] **Verify Supabase Auth Redirect URLs:** In Supabase Dashboard → *Authentication → URL Configuration*, ensure `syncognix://login-callback/` is listed under **Redirect URLs** so email verification and password recovery deep links open the app cleanly.
- [ ] **Live Device QA (Android 10–16):** Install `build/app/outputs/flutter-apk/app-release.apk` on at least one **Android 10 (API 29)** device/emulator and one **Android 14/15/16 (API 34–36)** device to test sign-in, password reset deep link, file upload/download, biometric toggle, theme switching, offline error recovery, and account deletion. *(Note: Local development machine had no connected physical devices or API 29–35 emulator images during build verification.)*
- [ ] **Capture Real Store Screenshots:** Take phone (and optional tablet) screenshots of the installed release build using synthetic demo data.
- [ ] **Create Play Reviewer Demo Account:** Create a dedicated demo client user in Supabase Auth with sample project/billing/document records and enter credentials in Play Console → *App Access*.
- [ ] **Add Web Account Deletion Instructions:** Confirm `https://syncognix.com/privacy` (or `/delete-account`) states how users can delete their Syncognix account and data from the web as well as inside the app.
- [ ] **Back Up Upload Keystore & Passwords:** Securely archive `D:\Syncognix\Mobile Apps\.signing\syncognix-upload-keystore.jks` and the credentials in `android/key.properties`.
- [ ] **Start with Internal Testing Track:** Upload `build/app/outputs/bundle/release/app-release.aab` to Google Play Console's **Internal Testing** track first to inspect Play's automated Pre-Launch Report across real Android 10–16 devices before submitting to Production.
