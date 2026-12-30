# Layer 00: skeleton

Goal: an empty app that runs, connects to Supabase, and has the folder structure. No auth, tables or features.

## Steps
- [x] 1. `git init` if needed. Scaffold Next.js (TypeScript, Tailwind, ESLint, App Router, `src/`, npm) into a temporary subfolder, then move it to the root. Keep the existing AGENTS.md, README.md and docs/; if the scaffold made its own AGENTS.md, append its framework notes to ours.
- [ ] 2. Add `@supabase/supabase-js` and `@supabase/ssr`. Create browser and server clients in `src/lib/supabase/`, plus session refresh as current Supabase and Next.js docs describe.
- [ ] 3. Add `.env.example` with the Supabase URL and publishable key names. Ensure `.env.local` is gitignored.
- [ ] 4. Placeholder pages: `/`, `/login`, `/my-list`, `/family`. Shared layout with a bottom nav.
- [ ] 5. Folders: `src/components/`, `src/features/`, `supabase/migrations/` (with .gitkeep).
- [ ] 6. Run lint and build; fix errors. Add setup and run commands to README.md.

## Done when
`npm run dev` shows all four pages at phone width, and lint and build pass.
