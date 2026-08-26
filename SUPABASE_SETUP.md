# Supabase Migration — LMS Project

This project was migrated from Firebase (Auth + Firestore) to **Supabase**
(Auth + Postgres + Realtime). The UI/UX is unchanged; only the backend layer
was replaced.

## 1. Create a Supabase project

1. Go to https://supabase.com and create a new project.
2. In **Project Settings → API**, copy:
   - Project URL → `REACT_APP_SUPABASE_URL`
   - `anon` public key → `REACT_APP_SUPABASE_ANON_KEY`
3. Create a `.env` file in the project root (copy from `.env.example`):

   ```bash
   cp .env.example .env
   ```

   Then paste your URL and anon key into `.env`.

## 2. Run the database migration

The schema (tables + RLS policies + realtime publication) lives in
`supabase/migrations/0001_init.sql`.

**Easiest:** open the Supabase dashboard → **SQL Editor → New query**, paste the
entire contents of `supabase/migrations/0001_init.sql`, and run it.

**CLI:** if you use the Supabase CLI, place the file under
`supabase/migrations/` (already done) and run:

```bash
supabase db push
```

### What the migration creates
- `profiles` (1:1 with `auth.users`, holds `name` + `type` `admin|student`).
  A trigger auto-creates a profile on every new auth user.
- `teachers`, `courses`, `results` (with `results.student_id → profiles.id`).
- **RLS**: admins can read/write everything; students can only read their own
  `results` (matched by `auth.uid()`, not by email).
- Realtime publication so admin screens update live.

## 3. Create the first admin

Sign-ups (and the admin "create student" flow) default to `type = 'student'`.
To promote the first admin, run this in the **SQL Editor** after creating the
user via the app's Signup page (or via Auth):

```sql
update public.profiles
set type = 'admin'
where email = 'you@example.com';
```

## 4. Deploy the Edge Function (admin user creation)

Creating/deleting student **logins** uses the Supabase Auth Admin API, which
requires the **service role key** — that key must never ship to the browser, so
it runs inside the Edge Function `supabase/functions/create-student/`.

Using the Supabase CLI:

```bash
supabase functions deploy create-student --no-verify-jwt
```

Set the Edge Function secrets (these are injected server-side automatically by
Supabase; `SUPABASE_URL` and `SUPABASE_ANON_KEY` are provided by the platform,
but the service role key must be set):

```bash
supabase secrets set SUPABASE_SERVICE_ROLE_KEY=<your-service-role-key>
```

> The function verifies the **caller is an admin** (via the caller's JWT +
> `profiles.type`) before doing any privileged action. Non-admins get a 403.

## 5. Local development

```bash
npm install
npm start
```

### Notes / behavior changes
- **Email confirmation:** for local testing, disable "Confirm email" under
  **Authentication → Providers → Email** so sign-ups can log in immediately.
- **Student results:** the student dashboard now shows *only the logged-in
  student's own results* (enforced by RLS on `auth.uid()`). The previous
  "search by any email" box was removed for security.
- **StudentRegistration:** "Add User" creates a real Supabase Auth login via
  the Edge Function (admin only). Edit updates the profile; Delete removes the
  auth user (and cascades the profile).

## 6. Files changed

| File | Change |
|------|--------|
| `package.json` | Removed `firebase`, `react-firebase-hooks`, `axios`, `redux`, `react-redux`; added `@supabase/supabase-js`. |
| `src/config/supabaseClient.js` | New: configured `supabase` client from env vars. |
| `.env.example` | New: Supabase URL + anon key placeholders. |
| `supabase/migrations/0001_init.sql` | New: tables, trigger, RLS policies, realtime publication. |
| `supabase/functions/create-student/index.ts` | New: admin-only Edge Function to create/delete student auth users. |
| `src/config/AuthContext.jsx` | New: session + profile provider (replaces `onAuthStateChanged`). |
| `src/config/ProtectedRoute.jsx` | New: `AdminRoute` / `StudentRoute` guards. |
| `src/config/approuter/approuter.js` | Uses `AuthProvider` + route guards; real route protection added. |
| `src/App.js` | Removed Redux `Provider`; renders `AppRouter`. |
| `src/pages/home.js` | Login via `supabase.auth.signInWithPassword` + profile lookup. |
| `src/pages/signup.js` | Signup via `supabase.auth.signUp` (profile auto-created by trigger). |
| `src/dashboard/Dashboard.js` | Logout via `supabase.auth.signOut`. |
| `src/dashboard/StudentRegistration.js` | Realtime `profiles`; create/delete via Edge Function; admin check from `profile.type`. |
| `src/dashboard/TeacherRegistration.js` | Supabase `.select/.insert/.update/.delete` + realtime. |
| `src/dashboard/CourseRegistration.js` | Supabase queries + realtime. |
| `src/dashboard/Results.js` | Supabase queries + realtime; duplicate-email check; `student_id` FK; fixed modal hack. |
| `src/dashboard/Student/StudentDashboard.js` | Loads own results by `auth.uid()`; logout via Supabase. |
| `src/components/Navbar.js` | Deleted (unused dead code). |
| `src/components/BATable.js` | Deleted (unused dead code). |
| `src/config/apis/axiosconfig.js` | Deleted (unused dead code). |
| `src/config/redux/*` (`store.js`, `cart.js`, `userslice.js`) | Deleted (unused dummy Redux store). |
| `src/config/firebaseConfig.js` | Deleted (Firebase no longer used). |
