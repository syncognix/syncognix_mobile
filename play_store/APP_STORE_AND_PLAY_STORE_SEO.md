# Syncognix V1.5 — Complete Google Play & Apple App Store SEO / ASO Launch Kit

This guide provides **ready-to-publish App Store Optimization (ASO) & Mobile SEO copy**, technical deep-linking manifests, screenshot storyboards, APK/AAB size build commands, and the exact **Owner Action Checklist** for both **Google Play (Android)** and **Apple App Store (iOS)**.

---

## 1. Keyword Strategy & Semantic Ranking Clusters

| Intent Cluster | Primary Keywords | High-Intent Long-Tail Queries |
|---|---|---|
| **Brand** | `Syncognix`, `SyncPulse` | `Syncognix app`, `Syncognix client portal`, `SyncPulse AI` |
| **Marketplace / Services** | `digital agency`, `web development`, `app development`, `AI automation` | `fixed scope web design`, `Shopify AI workflow`, `hire cloud DevOps studio`, `branding agency` |
| **Client Workspace** | `client portal`, `project tracker`, `milestones`, `project brief` | `track agency milestones`, `client deliverables portal`, `weekly project briefings` |
| **Growth & Operations** | `SEO management`, `CRM automation`, `managed IT`, `cloud DevOps` | `Google Business Profile management`, `HubSpot Zapier automation`, `retainer studio` |

> **Rule Applied:** All copy intentionally avoids hard-coded total service counts so listings stay evergreen and conversion-focused.

---

## 2. Google Play Store SEO / ASO Listing (`en-US`)

- **Package Name (Permanent):** `com.syncognix.mobile`
- **App Title (30 chars max — 29 chars used):**
  ```text
  Syncognix: AI Studio & Portal
  ```
  *(Alternative brand-pure option: `Syncognix` — 9 chars; the 29-char title above ranks directly for `AI`, `Studio`, and `Portal` in Play Store's highest-weighted field.)*
- **Short Description (80 chars max — 79 chars used):**
  ```text
  Fixed-scope web, app, AI & cloud packages with SyncPulse AI and Client Portal.
  ```
- **Primary Category:** `Business`
- **Play Console Tags (max 5):** `Business`, `Productivity`, `Project management`, `Marketing`, `Design`
- **Pricing:** Free (with native **Google Play Billing** in-app purchases & subscriptions)

### Google Play Full Description (4,000 chars max — SEO-Structured, ~2,050 chars)
```text
Syncognix brings multidisciplinary digital engineering, design, AI automation, cloud infrastructure, and your live Client Portal into one fast, transparent mobile workspace.

Whether you are launching a high-converting website, building a mobile app, wiring Shopify and CRM automations, or tracking an active studio engagement, Syncognix removes agency guesswork with fixed-scope packages and clear written deliverables.

ASK SYNCPULSE AI — INSTANT SCOPE MATCHING
• Describe your goal in plain language—such as "Shopify + AI workflow", "brand & website under $2k", or "cloud DevOps"—and SyncPulse AI matches you to transparent, Pro-verified packages in seconds.
• Compare Starter, Growth, and Scale tiers side by side with clear inclusions and zero hidden fees.
• Start a structured 5-step Project Brief when you need a tailored cross-discipline build.

FIXED-SCOPE DIGITAL DISCIPLINES
• Web & Mobile App Development (Shopify, Next.js, React, Flutter, Webflow, WordPress)
• AI Agents & Workflow Automation (Zapier, CRM intake, lead qualification, custom AI tools)
• Branding, UI/UX & Creative Systems (Figma design systems, identity, motion)
• Cloud, DevOps & Cybersecurity (AWS, Google Cloud, Azure, Docker, Kubernetes, Cloudflare)
• Growth, SEO & Google Business Profile Management
• Managed IT, CRM Platforms (HubSpot, Salesforce) & Ongoing Retainer Plans

NATIVE GOOGLE PLAY BILLING
• Purchase focused project packages, exclusive bundles, or monthly Engagement Plans (Launch, Growth, Continuity) directly through Google Play Billing with instant confirmation and easy subscription management.

LIVE CLIENT PORTAL (FOR REGISTERED CLIENTS)
• Delivery Milestones & Tasks: Track real-time project progress, phases, and weekly briefings.
• Secure Document Vault: Upload project assets and download final deliverables via private encrypted links.
• Invoices & Subscriptions: Inspect billing history and manage Google Play subscriptions.
• 24/7 Support Routing: Open and track support tickets directly with your dedicated delivery team.
• Privacy-First Controls: Dark & light themes, optional biometric Face ID / Fingerprint lock, zero ads, and one-tap in-app account deletion.

Questions or custom enterprise scope? Reach us at support@syncognix.com or https://syncognix.com.
```

### Google Play Release Notes (`v1.5.0`, max 500 chars — 392 chars)
```text
Welcome to Syncognix V1.5:
• Introducing SyncPulse AI — instant scope matching & 24/7 studio guidance via our new right-side drawer.
• True translucent Liquid Glass navigation with fluid spring motion.
• Upgraded marketplace discovery with interactive Starter / Growth / Scale package tabs.
• Native Google Play Billing checkout & subscription management.
• Faster, leaner app size & dark/light polish.
```

---

## 3. Apple App Store SEO / ASO Listing (`en-US`)

- **Bundle Identifier:** `com.syncognix.mobile` *(update from `com.example.syncognixMobile` in Xcode before archiving — see Section 6)*
- **App Name (30 chars max — 29 chars used):**
  ```text
  Syncognix: AI Studio & Portal
  ```
- **Subtitle (30 chars max — 29 chars used):**
  ```text
  Web, AI, Cloud & Client Hub
  ```
- **Promotional Text (170 chars max — editable anytime without an app review — 156 chars):**
  ```text
  Meet SyncPulse AI: describe your goal and match to fixed-scope web, mobile, branding, AI automation, and cloud packages—then track every milestone live.
  ```
- **Keywords Field (100 chars max — ZERO spaces after commas, ZERO words repeated from Name/Subtitle — 99 chars):**
  ```text
  agency,shopify,automation,devops,branding,seo,crm,milestones,brief,saas,app,design,retainer,support
  ```
- **Primary Category:** `Business` | **Secondary Category:** `Productivity`
- **Age Rating:** `4+`

### Apple App Store Description
*(Reuse the clean Google Play Full Description above, replacing "Google Play Billing" with "Apple In-App Purchase" / "App Store Subscriptions" to satisfy Apple Guideline 3.1.1 & 2.3.10 — never mention "Google Play" in iOS App Store metadata!)*

### Apple App Privacy Nutrition Labels
- **Data Linked to You (Not Used to Track You):** Contact Info (Name, Email, Phone), User ID (Better Auth UUID), User Content (Project briefs, support tickets, portal files).
- **Data Not Collected:** Location, Contacts, Browsing History, Diagnostics/Crash Ad SDKs, Advertising Data.

---

## 4. Technical Mobile SEO (App Indexing & Cross-Web Authority)

### 4.1 Android App Links (`https://syncognix.com/.well-known/assetlinks.json`)
Already wired in `android/app/src/main/AndroidManifest.xml` (`android:autoVerify="true"`). Host this exact JSON with `Content-Type: application/json` at `https://syncognix.com/.well-known/assetlinks.json` (replace `<PLAY_APP_SIGNING_SHA256>` with your Play Console App Signing fingerprint):

```json
[
  {
    "relation": ["delegate_permission/common.handle_all_urls"],
    "target": {
      "namespace": "android_app",
      "package_name": "com.syncognix.mobile",
      "sha256_cert_fingerprints": [
        "59:44:35:C5:50:30:55:65:4A:28:F7:CE:9E:02:3C:8C:7C:93:31:F4:E1:9C:AF:82:FB:84:25:A8:57:5D:0A:FA",
        "<PASTE_GOOGLE_PLAY_APP_SIGNING_SHA256_HERE>"
      ]
    }
  }
]
```

### 4.2 iOS Universal Links (`https://syncognix.com/.well-known/apple-app-site-association`)
Host with `Content-Type: application/json` (no `.json` extension):

```json
{
  "applinks": {
    "apps": [],
    "details": [
      {
        "appID": "<APPLE_TEAM_ID>.com.syncognix.mobile",
        "paths": [
          "/services*",
          "/plans*",
          "/exclusive-offers*",
          "/solutions*",
          "/start*",
          "/about*",
          "/how-we-work*",
          "/contact*"
        ]
      }
    ]
  }
}
```

### 4.3 Website `<head>` Cross-Ranking Tags on `syncognix.com`
Add these tags to `syncognix.com` to convert organic web traffic into high-retention mobile installs (boosting store velocity rankings):

```html
<meta name="apple-itunes-app" content="app-id=<YOUR_APP_STORE_ID>, app-argument=https://syncognix.com/">
<link rel="alternate" href="android-app://com.syncognix.mobile/https/syncognix.com/">
```

---

## 5. High-Converting 7-Slide Screenshot Storyboard (Both Stores)

| Slide | Headline Caption (Top Overlay) | Screen to Capture |
|---|---|---|
| **01** | **Your Next Move. Made Real.** | Home screen with SyncPulse Hero 3 kinetic stack + Liquid Glass nav |
| **02** | **Ask SyncPulse AI Anything** | Right-Side SyncPulse AI Drawer showing live matched packages |
| **03** | **Fixed-Scope Digital Disciplines** | Explore Services marketplace with Popular Pro cards & search |
| **04** | **Transparent Starter, Growth & Scale** | Service Detail segmented package tabs + sticky Play checkout bar |
| **05** | **Launch in 5 Guided Steps** | Interactive Project Brief wizard with readiness meter |
| **06** | **Track Every Milestone Live** | Client Portal dashboard (demo account data only, zero real PII) |
| **07** | **Built for Light & Dark Craft** | Account & Settings / About Studio in crisp Light Mode |

---

## 6. Lean Production Release Build Commands (APK Size Optimization)

> **Why `app-debug.apk` was 168 MB:** Debug builds bundle an uncompiled 91.6 MB Dart `kernel_blob.bin`, all 3 CPU ABIs (`arm64-v8a` + `armeabi-v7a` + `x86_64`), Vulkan validation layers (15.7 MB), and unshaken fonts. Production builds strip all of these!

Once `android/key.properties` is in place, run:

```bash
# 1. Google Play Store Upload (Recommended — Play serves ~18–22 MB per device!)
flutter build appbundle --release --tree-shake-icons --obfuscate --split-debug-info=build/symbols

# 2. Direct Sideload Split APKs (~18–24 MB for arm64-v8a!)
flutter build apk --release --split-per-abi --tree-shake-icons --obfuscate --split-debug-info=build/symbols

# 3. iOS App Store IPA (requires Xcode active via sudo xcode-select + Apple Team ID)
flutter build ipa --release --tree-shake-icons --obfuscate --split-debug-info=build/ios-symbols
```

---

## 7. Required From Your Side (Owner Action Checklist)

These items require your private accounts, keys, or admin credentials and cannot be executed automatically:

1. **Production Android Upload Keystore (`android/key.properties`):**
   - Copy `android/key.properties.example` → `android/key.properties` on your Mac and point `storeFile` to your backed-up `syncognix-upload-keystore.jks` with your real passwords. (Never commit `android/key.properties`.)
2. **Google Play Console Products & Subscriptions (Billing SKUs):**
   - In **Play Console → Monetize → Products / Subscriptions**, create and activate these fallback + core SKUs so one-tap checkout goes live immediately:
     - One-time products: `syncognix_plan_launch`, `syncognix_consultation_150`, `syncognix_tier_starter`, `syncognix_tier_growth`, `syncognix_tier_scale`
     - Subscriptions: `syncognix_plan_growth`, `syncognix_plan_continuity`, `syncognix_sub_monthly_core`
     - *(Optional per-service SKUs follow `syncognix_svc_<service_slug>_<tier>` up to 40 chars.)*
3. **Google Play Console Store Setup & Verification:**
   - Upload `build/app/outputs/bundle/release/app-release.aab` to **Internal Testing** first.
   - Paste the Google Play ASO title, short/full descriptions, Data Safety answers (`play_store/PLAY_STORE_LISTING_AND_COMPLIANCE.md`), and demo credentials (`demo@syncognix.com`).
   - Add your Play App Signing SHA-256 fingerprint to `https://syncognix.com/.well-known/assetlinks.json`.
4. **Apple Developer Account & Xcode Setup (for iOS App Store):**
   - Run once in Terminal: `sudo xcode-select -s /Applications/Xcode.app/Contents/Developer`
   - Open `ios/Runner.xcworkspace` in Xcode, set **Bundle Identifier** to `com.syncognix.mobile`, select your **Apple Developer Team**, add **Associated Domains** (`applinks:syncognix.com`), and enable **In-App Purchase** capability.
   - Register matching IAP & Subscription SKUs in **App Store Connect**, upload the build via Xcode Organizer / Transporter, and paste the Apple ASO copy + 100-char keywords above.
5. **Hostinger Website & MySQL Deploy (`u420301099_syncognix`):**
   - Deploy the updated `/Applications/ServBay/www/Github/syncognix` Next.js build (with `app/api/mobile/*` and `bearer()` Better Auth plugin) to Hostinger.
   - Run `npm run db:migrate` (if not already up to date) and seed your reviewer account with `DEMO_REVIEWER_PASSWORD="YourStrongPassword!2026" node scripts/seed-play-reviewer.mjs`.
   - Publish `/.well-known/assetlinks.json`, `/.well-known/apple-app-site-association`, and a visible **Account Deletion** section on `https://syncognix.com/privacy`.
