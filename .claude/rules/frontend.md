---
paths:
  - "canisters/frontend/**"
---

# Frontend

- Unit tests: `tests/*.test.ts(x)` (vitest; mock `app/lib/api`, which builds an actor on import).
  Browser tests: `tests/e2e/` (Playwright), run only with `E2E_LOCAL=1` against the locally
  deployed site; never against mainnet.
- Admin calls go through `useAdmin().call((api) => api.adminX(...))`: `api` is the actor bound
  to the signed-in Internet Identity. Never pass the principal or a token as an argument.
- `scripts/seo-plugin.ts` calls `icp canister call backend listNews` at build time to write
  sitemap.xml/robots.txt.
