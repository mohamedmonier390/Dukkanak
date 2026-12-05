# Dukkanak — starter project

Arabic-first shop management starter for small grocery shops and supermarkets.

## Current scope
This is the **initial source scaffold**, not a finished or publishable app.
It includes:
- Flutter Android/Web application shell with Arabic RTL navigation.
- Dashboard, products, sales, purchases and settings screen placeholders.
- Supabase PostgreSQL starter migration with company/store scoping and RLS.
- Product and stock-movement data model foundations.

## Stack
- Flutter (one UI codebase for Android and Web)
- Supabase Auth + PostgreSQL
- Planned offline storage: SQLite on Android and IndexedDB on Web
- Planned sync: durable outbox, idempotency keys, server-side validation

## Run
1. Install Flutter stable and enable web: `flutter config --enable-web`
2. From this directory run `flutter create .`
3. Run `flutter pub get`
4. Add your Supabase URL and publishable key using `--dart-define`:
   ```
   flutter run -d chrome \
     --dart-define=SUPABASE_URL=https://YOUR_PROJECT.supabase.co \
     --dart-define=SUPABASE_ANON_KEY=YOUR_PUBLISHABLE_KEY
   ```
5. For Android, select a connected device and run `flutter run`.

Do not put a Supabase service-role key in the app.

## Database
Review `supabase/migrations/0001_initial_schema.sql` and apply it to a
development Supabase project only after reviewing the policies. This starter
intentionally does not create demo users or expose private keys.

## Not implemented yet
Authentication screens and flows, actual CRUD, barcode scanning, invoice
posting, stock valuation, local persistence, sync conflict resolution,
printing, subscriptions, AdMob, tax integrations and production CI/CD.
