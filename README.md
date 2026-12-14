# UMKM.go

UMKM.go is a Flutter app for small businesses, built for mobile and designed to
run on iOS 15 or later (including iPhone 7), Android, and web. The current
cloud foundation uses Supabase Auth, Postgres, tenant-aware access controls,
and server-side transactions. It does not include demo accounts or sample
business data.

## Implemented cloud workflows

- Email/password sign-up and sign-in, email verification, password reset, and
  first-business setup through Supabase Auth.
- Business membership and role-aware workspace selection.
- Cloud dashboard, product catalog and opening stock, branch stock visibility,
  low-stock/expiry alerts, and FEFO stock deduction during sales.
- POS sales with cash, manually confirmed QRIS/bank-transfer payments, and
  customer receivables; sale, stock changes, payments, and journal entries are
  recorded atomically by Postgres functions.
- Customer records, outstanding receivables, and recording received payments.
- Journal, profit/loss, and balance views based on stored accounting entries.

Automated QRIS/gateway settlement is not integrated. Staff/team invitations,
supplier purchase orders and returns, expenses, inventory counts/transfers,
sales returns, and period closing are not implemented yet; do not treat the
current app as covering all UC-01–UC-27 or as a complete accounting system.
Confirm tax/accounting rules with a qualified professional before operational
use.

## Supabase setup

1. Create a Supabase project and configure email/password authentication.
2. Apply the migration in `supabase/migrations/` to the project. For example,
   with the Supabase CLI linked to the project:

   ```powershell
   supabase link --project-ref YOUR_PROJECT_REF
   supabase db push
   ```

3. Add this exact redirect URL to **Authentication > URL Configuration >
   Redirect URLs**:

   ```text
   com.umkmgo.app://login-callback/
   ```

4. Configure the app with the project URL and its public anon/publishable key.
   Never use or expose a `service_role` key in the app, a build argument, or
   GitHub Actions.

For a local run in PowerShell:

```powershell
flutter pub get
flutter run --dart-define="SUPABASE_URL=https://YOUR_PROJECT_REF.supabase.co" --dart-define="SUPABASE_ANON_KEY=YOUR_PUBLIC_KEY"
```

Without valid Supabase configuration, the app intentionally displays setup
instructions rather than allowing a demo login.

## iOS build and Windows installation

Windows cannot build or sign iOS apps locally because Apple's Xcode toolchain
requires macOS. The GitHub Actions workflow
`.github/workflows/build-ios-ipa.yml` builds an unsigned IPA for Sideloadly.
Before running it, add repository secrets named `SUPABASE_URL` and
`SUPABASE_ANON_KEY`, then run the workflow from the **Actions** tab. The build
fails if either secret is absent.

Download and extract the `UMKM.go-iOS-IPA` artifact, connect the iPhone with
Apple device drivers/iTunes installed, trust the computer on the iPhone, and
load `UMKM.go.ipa` in Sideloadly. Signing and Apple ID credentials are handled
by Sideloadly on the user's computer, never in this repository. A free Apple
ID provisioning profile typically expires after seven days; this is a
personal test-install path, not App Store distribution.

## Validation

```powershell
dart format lib test
flutter analyze
flutter test
```
