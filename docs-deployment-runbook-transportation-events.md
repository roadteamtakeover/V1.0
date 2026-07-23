# Deployment Runbook — Transportation + Events (Item 1)

Everything code-side has just been re-verified: the Transportation and Events forms'
submit logic was tested end to end (row generation, validation, required-specifics
checks), their fields were cross-checked column-for-column against their schema
files with no drift found, and both tabs in `admin-review.html` render correctly
against realistic mock data. What's left is entirely account-side — things only
you (or a developer with access to your Supabase/Netlify accounts) can do. This
is the exact sequence.

## 1. Create a Supabase project (skip if you already have one)
1. Go to [supabase.com](https://supabase.com) → New Project.
2. Pick a name, a database password (save it somewhere safe), and a region close to your users.
3. Wait for provisioning to finish (~2 minutes).

## 2. Run the SQL schemas
In the Supabase dashboard: **SQL Editor → New Query**.

- Paste in `transportation_schema.sql`, run it.
- Paste in `event_schema.sql`, run it.
- (If you're also setting up Tours/Photographers/Tailgate at the same time, their schema files go here too — but for this item, just these two.)

Each script creates its table, its storage buckets, and its Row-Level Security policies in one shot. If a script errors, read the error message — the most common cause is running it twice (the scripts use `if not exists` guards, so a second run should just no-op cleanly, not error).

**Verify:** In the Supabase dashboard, go to **Table Editor** and confirm you see `transportation_listings` and `event_listings`. Go to **Storage** and confirm you see the four buckets (`vehicle-photos`, `insurance-docs`, `event-photos`, `event-coi-docs`).

## 3. Get your credentials
In the Supabase dashboard: **Project Settings → API**.
- Copy the **Project URL** (looks like `https://xxxxx.supabase.co`)
- Copy the **anon / public** key (NOT the `service_role` key — that one must never go in client-side code)

## 4. Fill in credentials in all three files
Each file has the same two lines near the top of its script section:
```js
const SUPABASE_URL = 'YOUR_SUPABASE_PROJECT_URL';
const SUPABASE_ANON_KEY = 'YOUR_SUPABASE_ANON_KEY';
```
Replace both placeholder strings with your real values in:
- `transportation-provider-form.html`
- `events-listing-form.html`
- `admin-review.html`

All three should use the *same* URL and anon key — they're all talking to the same Supabase project, just different tables within it.

## 5. Test for real, in this order
1. Open `transportation-provider-form.html` in a browser. Fill out a real test submission (any values), upload a photo and an insurance doc, submit.
   - **Expected:** confirmation banner appears, submit button changes to "Application Submitted ✓".
   - **Verify in Supabase:** Table Editor → `transportation_listings` — a new row should appear with `status = pending`, and Storage → `vehicle-photos` / `insurance-docs` should each have a new file.
2. Repeat the same for `events-listing-form.html` → check `event_listings` + `event-photos` / `event-coi-docs`.
3. Open `admin-review.html`, sign in (Supabase Auth — see note below if you haven't set this up), and check:
   - The **Transportation** tab shows your test submission with the right details, and the count badge matches.
   - The **Events** tab shows your test submission the same way.
   - Click **Approve** on one, **Reject** on the other. Confirm in Table Editor that `status` actually flips to `approved` / `rejected` on the right row.

> **Note on admin-review.html login:** this file expects Supabase Auth to be set up for staff accounts. If you haven't created any staff logins yet, go to **Authentication → Users** in the Supabase dashboard and manually add one (email + password) so you have something to sign in with during this test.

## 6. Deploy to Netlify
1. If this isn't already a Netlify site: [netlify.com](https://netlify.com) → **Add new site → Deploy manually**, and drag in the folder containing all your HTML files (or connect it to a Git repo if you'd rather it auto-deploy on push).
2. If it's an existing site: just re-drag the updated files (or push to the connected repo) — the ones that changed are `transportation-provider-form.html`, `events-listing-form.html`, and `admin-review.html` (now with real credentials baked in).
3. Once deployed, repeat step 5's tests against the *live* Netlify URLs, not just local files — this catches anything that behaves differently once it's actually hosted (e.g. CORS settings on the Supabase project needing your Netlify domain allow-listed, which is the most common thing to trip on here).

## 7. If something breaks
- **"This form is not connected to a database yet" alert** → the URL/key placeholders weren't actually replaced, or there's a typo. Double check step 4.
- **Upload fails with a permissions error** → the storage bucket policies didn't get created. Re-run the schema file's storage section, or check Storage → Policies in the dashboard.
- **Row doesn't show up in admin-review.html** → most likely `status` isn't `pending` (check Table Editor directly), or you're signed into admin-review.html as a role that doesn't have the "Staff can view all" policy applied — confirm you're using `authenticated`, not `anon`, credentials there.
- **CORS error in the browser console on submit** → add your Netlify domain to Supabase's allowed origins under Project Settings → API → CORS.
