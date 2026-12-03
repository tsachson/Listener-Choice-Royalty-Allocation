# Project memory

## Product intent & audience

- Music royalty tracking/engine app: shows artists (500), listeners (1,000), and play records (~876k), with a listener selector, play counts, and a payout table.
- Backend: Supabase; connection credentials supplied via `.env` (Vite), which had been missing and was restored.

## Brand personality & voice

- Data-driven, production-quality tooling feel; error states should be plain and reassuring (e.g., "Connection Problem" message with refresh guidance).

## Visual design & UX direction

- Loading UX should never hang silently: show clear, actionable error states when data fetching or connection fails (pattern established after the "endless Loading…" bug).
- UI stack: JSX + Tailwind CSS, React hooks, lucide-react for icons/logos (see `.bolt/prompt` for authoritative global instructions).

## Decisions, constraints & rationale

- Stack: Vite + React (JSX), Tailwind, lucide-react; avoid installing extra UI/icon/theme packages unless required.
- Supabase is the sole data layer; env vars must be present in `.env` at build/run time or the app fails fast.
- Prefer graceful failure: catch connection errors, render an explicit error screen rather than an indefinite spinner.

## Open questions & assumptions

- Assumes public read access in Supabase is intentionally open (verified as allowed for all reads).
- Whether any admin/auth flows or write operations will be added later is unknown.