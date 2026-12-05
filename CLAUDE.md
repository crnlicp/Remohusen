@~/.claude/icp/RULES.md

# Remohusen

Website and admin panel for Remohusen, a Swedish construction/renovation company.
Public site (sv/en) plus a lazy-loaded admin CMS: slides, news, about page, images,
contact messages, editors and admins. Admins sign in with Internet Identity.
Accounting/invoicing is the separate Bokonomi app (plan: `docs/accounting-module-plan.md` in the bokonomi repo), not part of this site.

## Layout: flat (one backend, one frontend)

- `canisters/backend` (`backend`): Motoko, `mo:core`, enhanced orthogonal persistence.
  `src/main.mo` composes `src/mixins/*`; pure logic in `src/lib/*`; Candid in `src/backend.did`.
- `canisters/frontend` (`frontend`): React 19 + Vite + Tailwind v4 + `react-router`
  (library mode, `app/main.tsx`), npm (`package-lock.json`). Static-site recipe, output `dist/`.
  Bindings are generated into `app/bindings/` from `../backend/src/backend.did`.

## Root commands

- `npm run check`: `mops check` in the backend
- `npm test` (= `npm run test:all`): mops check, all mops tests, typecheck, vitest, Playwright;
  `test:backend:*` / `test:frontend:*` run one area
- `npm run build`: frontend typecheck + build
- `npm run dev`: Vite dev server (needs the backend deployed locally)
- `npm run deploy:local`: `scripts/deploy-local.sh` starts the network on the first free port
  from 8000, deploys as `anonymous` (or `$ICP_IDENTITY`), writes `docs/local-urls.md`

Local URL: http://frontend.local.localhost:<port>/ (admin at `/admin`); the port is in
`docs/local-urls.md`. No fixed `gateway.port` in `icp.yaml`.

## Boundaries

- Admins are Internet Identity principals; every admin method checks `caller`, never a
  token argument. A controller adds the first admin with
  `icp canister call backend addAdmin '(principal "<p>")'` (`FIRST_ADMIN=<p> npm run deploy:local`,
  `npm run admin:add`). The Access denied page shows this command, so keep `addAdmin` stable.
- Production domain is `remohusen.se`: `SITE_URL` in `canisters/frontend/.env.production`
  and `canisters/frontend/public/.well-known/ic-domains` must stay in sync.
- No mainnet canister IDs exist yet (`.icp/data` is empty).
- User-facing copy is Swedish first, English second (`L10n = { sv; en }`).
