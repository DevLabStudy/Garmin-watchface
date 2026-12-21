# DARKTECH Watch Face for Garmin

DARKTECH is a modern, tactical, and data-driven watch face designed for Garmin devices, combining a clean digital interface with essential daily metrics.

## Features (Free Version)
* Crisp and clear digital time display
* Configurable date format and leading zero
* Battery percentage and optional step progress indicator
* Step counter
* Designed for both round and rectangular Garmin displays

## Pro features
* Dark or inverted light theme
* Configurable subscreen and bottom metric fields
* Selectable progress source and Tactical or Minimal layout

## Project Structure
* `source/` - Monkey C source code
* `resources/` - App resources, graphics, and string definitions
* `manifest.xml` - App configuration and permissions
* `monkey.jungle` - Build configuration file

## Pro license backend

1. Apply `supabase/schema.sql` to your Supabase project and deploy the
   `verify-license` Edge Function.
2. Configure the function's `SUPABASE_URL`, `SUPABASE_ANON_KEY`, and
   `SUPABASE_SERVICE_ROLE_KEY` environment values. Keep the service-role key
   on the server only.
3. Replace the URL and public anon-key placeholders in
   `source/LicenseService.mc` before building the app. Until configured,
   license verification fails closed and the watch face stays in Free mode.
4. Add licenses to `public.licenses` using the SHA-256 hash of the trimmed
   license key in `key_hash`; the plaintext key is never stored in the table.

The anon key in the watch app is public. License activation is enforced by
the Edge Function and by the watch face's runtime Pro checks.
