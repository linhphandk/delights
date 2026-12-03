# Front-end toolchain mirrors noshi-front

Delights' front end uses the same toolchain and library set as the founder's existing `noshi-front` project, so both projects stay operable with one set of conventions: React 19 SPA built with Vite, TypeScript, Tailwind CSS 4, TanStack Query, react-hook-form, Radix Themes, Vitest, Playwright, and husky.

One deliberate divergence: no orval and no separate API backend. Noshi's front generates its typed client from a Rust backend's OpenAPI spec; Delights uses Supabase directly (ADR 0008) — the SPA talks to Supabase's client SDK with row-level security, so there is no API contract to generate. If a custom backend ever appears, adopt orval at that point.
