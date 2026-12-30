# Dibs (working name)

Family wishlist web app. Members list what they want; others in the family claim items to buy, without the owner knowing.

## Stack
Next.js (App Router), TypeScript strict, Tailwind, Supabase (Postgres, Auth, RLS). npm. Mobile first. Use latest stable versions and check their current docs before writing setup code.

## Product rules (never break)
1. An item's owner can never read claim or purchase data for it. Enforce with RLS, not only UI.
2. Claims live in their own table, never as columns on items.
3. One active claim per item, enforced by a unique constraint.
4. Users see only their own family's data.
5. Deleting an item is a soft delete; its claimer still sees it as "removed by owner".

## Work rules
- Work only on the current layer file in docs/. No extra features.
- Read only the files the task needs.
- Ask before adding an unlisted dependency or changing the schema.
- Secrets go in .env.local (never commit). Keep .env.example current. No service-role key in client code.
- A layer is done when `npm run lint` and `npm run build` pass.
- Reply briefly: files changed, how to verify. No code recaps.

## Handoff (mandatory)
The session may end without warning. After EACH step, not at the end:
1. Tick it in the layer file.
2. Overwrite "Status" below (max 10 lines).
3. Commit: `layer-XX: step N`.

A new agent: read this file and the current layer file, run `git status`, then continue from "Next". Do not redo ticked steps.

## Status
- Layer: 01 (docs/layer-01-auth.md) — code + migration written, build blocked by env
- Done: steps 1–4; migration for profiles, families, family_members + RLS + RPCs (not run)
- Next: apply migration in Supabase, run `npm run build` outside restricted loopback env, tick step 5
- Blockers: `next build` Turbopack IPC fails with `connect EPERM 127.0.0.1` on Node 24.14.1
- Decisions: Next.js 16 proxy.ts, getClaims(), NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY; 1 family/user via PK on family_members.user_id

<!-- BEGIN:nextjs-agent-rules -->

## This is NOT the Next.js you know

This version has breaking changes — APIs, conventions, and file structure may all differ from your training data. Read the relevant guide in `node_modules/next/dist/docs/` (resolved from this file's directory; in monorepos the `next` package may not be visible from the repo root) before writing any code. Heed deprecation notices.

This block is written and re-added by `next dev` — verify at `node_modules/next/dist/server/lib/generate-agent-files.js`. Removing it from a diff only re-creates the uncommitted change; committing it with your work keeps the tree clean.

<!-- END:nextjs-agent-rules -->

<!-- BEGIN:nextjs-agent-upgrade -->

## Next.js upgrade reminders

Upgrade reminders emitted by this project's installed Next.js CLI during `next dev` or `next build` are part of the `experimental.agentUpgrade` workflow. Follow these reminders' instructions while respecting user instructions declining upgrades.

<!-- END:nextjs-agent-upgrade -->
