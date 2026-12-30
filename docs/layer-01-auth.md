# Layer 01: Google sign-in

Goal: Google sign-in with Supabase Auth, `/auth/callback`, sign out, and route gating so signed-out users can only see `/` and `/login`.

## Steps
- [x] 1. Add Google sign-in button and update `/login` (reads `?error` and optional `?next`).
- [x] 2. Add `/auth/callback` route handler to exchange OAuth code for a session.
- [x] 3. Add sign out server action and button (shown in bottom nav when signed in).
- [x] 4. Gate routes in `src/lib/supabase/proxy.ts` so signed-out users can only see `/` and `/login` (plus `/auth/callback`).
- [ ] 5. Run `npm run lint` and `npm run build`; fix any errors. (`lint` and `tsc --noEmit` pass; `next build` blocked by `EPERM 127.0.0.1` Turbopack child-process IPC in this environment.)

## Done when
Signed-out users visiting `/my-list` or `/family` redirect to `/login`; `/` and `/login` remain accessible; Google sign-in redirects through `/auth/callback`; sign out clears the session; lint and build pass.
