# Syncognix Mobile (Flutter — Android & iOS)

Native Flutter mobile application recreating **https://syncognix.com/** and the complete **Syncognix Client Portal**.

## Features Implemented
- **Design System**: Syncognix dark brand palette (`#07110D` background, `#78A984` primary green, `#82B8A5` mint, `#FFFFFF` foreground, Inter typography, official Syncognix SVG wordmark & mark).
- **Complete Public Website**:
  - Homepage (Hero, 32-platform ecosystem, Featured Services, Explore grid, Partnership philosophy, 146 Services metrics, 4-step Delivery Process, Written Guarantees, FAQ accordion, Consultation CTA, Newsletter & US Offices footer)
  - Full **146-Service Catalog** across **11 Disciplines** with search, category filters, individual service detail pages, deliverables, 3-tier transparent pricing, native Google Play Billing in-app purchases, FAQs, and related services
  - Business Solutions, Exclusive Offers (GMB, Website, Social Media, Bundles), Engagement Plans (Launch, Growth, Continuity), About Syncognix, How We Work, Contact Form, 5-Step Guided Project Brief with live Brief Readiness meter, and Legal policies
- **Authentication & Complete Customer Portal**:
  - Magic-link & Email/Password Sign In, Sign Up, Forgot Password, and Biometric Login Lock (`local_auth` + `flutter_secure_storage`)
  - Projects dashboard, project progress, milestones, weekly briefings, Documents with Supabase Storage file upload, Billing & Invoices with native Google Play Subscriptions management, Support Tickets, and Account Settings
- **Adaptive 5-Tab Navigation**: Home, Services, Projects, Support, Account.

## Running with Live Supabase Backend
Never embed `service_role` keys in the app. Pass your Supabase URL and public Anon Key via `--dart-define`:

```bash
flutter run \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_KEY
```

Apply `supabase/schema.sql` in your Supabase SQL Editor if your tables and Row Level Security policies are not already created.

## Release Builds
```bash
# Android App Bundle (Google Play)
flutter build appbundle --release \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_KEY

# iOS IPA (App Store — run on macOS with Xcode)
flutter build ipa --release \
  --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
  --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLIC_ANON_KEY
```
