# Plan: standalone accounting app (Bokonomi, an Axelkod product), used by Axelkod and Remohusen

Status: phase A and step D3 done (2026-12-02); B, C, D1–D2 not started. Decided on 2026-12-02:

- Accounting becomes its own application, not part of each website's admin panel.
- Axelkod moves to it.
- Remohusen retires its Documents section and uses it.
- Remohusen's admin login moves to Internet Identity (II).

## Target

```text
bokonomi (new repo, one codebase)                       one instance per company
├── canisters/backend/accounting   moved from Axelkod, unchanged at first
├── canisters/backend/vault        moved from Axelkod, unchanged at first
└── canisters/frontend/app         the accounting UI + its own shell (II login, layout, nav)

axelkod.se admin  ── "Bokonomi →" link ──▶ bokonomi.axelkod.se    (Axelkod's instance)
remohusen.se admin ── "Bokonomi →" link ──▶ bokonomi.remohusen.se (Remohusen's instance)
```

- **One company per instance:** each instance has its own `accounting`, `vault` and frontend
  canisters and its own domain. This is the strongest isolation, and the accounting canister
  already holds a single company.
- **No coupling to the websites:** the website admin only links out. Each app has its own II
  sign-in. II principals differ per origin, so each app sets up its first admin or owner itself.
- **Branding per company** lives in accounting settings: company name, logo and accent
  colour. The accent colour is applied to the existing CSS variables (`--brand`,
  `--brand-soft`, …). The UI kit and layout stay Axelkod's.
- **SaaS later, only if needed:** one shared frontend plus a directory canister that maps a
  principal to that company's canisters. Out of scope for now.

## Phases

### A. Remohusen admin login with Internet Identity (done)

This follows the Axelkod `site` pattern (`whoami`, `listAdmins`, `addAdmin`, `removeAdmin`,
`FIRST_ADMIN` in the deploy script).

| # | Step | Check |
|---|------|-------|
| A1 | Backend: an admin set of principals. Every admin method checks `caller`, and anonymous callers are rejected. The `token` parameter is removed from the admin methods; username, password, sessions and lockout are removed. A pending migration maps the old `AuthState` to an empty admin set. | `mops check`, `mops test` (admin set rules), stable check |
| A2 | First admin: `addAdmin` by a controller while no admin exists, or by an admin. `FIRST_ADMIN=<principal> npm run deploy:local` calls it, and later the mainnet deploy does too. This replaces `bootstrapAdmin` / `resetAdminCredentials`: a controller can always re-add an admin. | script run on local |
| A3 | Frontend: `@icp-sdk/auth` sign-in on `/admin`, mainnet II by default and local II for tests (`ii: true` in `icp.yaml`). An "Åtkomst nekad / Access denied" page shows the principal to give the controller. The password pages and the Account page are removed; an Admins page manages principals. | typecheck, vitest, Playwright sign-in with local II |
| A4 | Docs: CLAUDE.md (the boundary about `bootstrapAdmin` names is replaced), README, RULES-compatible scripts | review |

Done 2026-12-02. Every admin method checks `caller` (the `token` parameter is gone), and the
migration `20261202_150000.mo` drops the password and session state. Documents was removed
first, so it was not converted.

### B. Create `bokonomi` from Axelkod (in a new repo)

| # | Step | Check |
|---|------|-------|
| B1 | New repo in the grouped layout. Move `accounting` + `vault` (code, migrations, `deployed/*.most`, 14 mops test files) with no logic changes. | `mops check` + `mops test` for both |
| B2 | Move the UI (`app/admin/accounting`, `app/routes/admin/accounting`, its `ui/` kit, `pdf/`, `i18n/`) into `canisters/frontend/app`. Routes go under `/`, in library or framework mode as Axelkod uses them today. | typecheck, unit specs |
| B3 | Own shell: II login, layout, nav, toast, language switch. Replaces the imports from Axelkod's `admin/*` and `components/*`. | `grep` shows no host imports; Playwright |
| B4 | Branding from settings: name, logo, accent colour. Replace the "Axelkod Ekonomi" strings with "Bokonomi" (`backup.ts`, `sysdoc.ts`, `payroll.ts` AGI program name, `pdf/layout.ts`, `crumbs.tsx`, the bundled logo). The company prefill comes from a setup step instead of `site.getContactInfo()`. | visual light/dark check, axe |
| B5 | Scripts: `scripts/deploy.sh local\|ic` with `FIRST_OWNER`, the instance name and domain; the free-port network start; `docs/local-urls.md`; root `test:*` scripts per RULES.md | local deploy, `npm test` |
| B6 | Tests moved: mops, unit, API and e2e (local II), with fixtures (XSD, AGI) | full suite green |

### C. Axelkod moves to its `bokonomi` instance

This touches live mainnet state, so each step needs explicit approval.

| # | Step | Check |
|---|------|-------|
| C1 | Decide how to keep data: **keep the canister IDs** (preferred: move the controller/ID mapping into the bokonomi repo's `.icp/data` and upgrade them with the same Wasm), or back up and restore into new canisters. | dry run on local copies (`backup`/`restore` environments) |
| C2 | Deploy the bokonomi frontend for Axelkod (`bokonomi.axelkod.se`) against those canisters. II principals change with the new origin, so owners must re-register their roles. Add an owner mapping step or a temporary admin call. | sign-in, roles, books, attachments, PDFs |
| C3 | Remove the embedded accounting UI and routes from Axelkod's `web`; the admin gets an "Bokonomi →" link. Remove `accounting` + `vault` from Axelkod's `icp.yaml`. | Axelkod `npm test`, deploy |

Open risk: **vetKeys-encrypted attachments and personal numbers are derived per canister.**
If the canister IDs stay the same, the keys still work. New canisters would need re-encryption
during restore, so check before choosing the C1 path.

### D. Remohusen uses its `bokonomi` instance and retires Documents

| # | Step | Check |
|---|------|-------|
| D1 | Deploy a Remohusen bokonomi instance (`bokonomi.remohusen.se`), set the first owner, and complete the company setup (BAS, VAT, ROT settings). | issue a test invoice and post it |
| D2 | Admin: an "Bokonomi →" link in the nav and dashboard, with the URL from site settings (empty = hidden). This is the toggle. | vitest |
| D3 | **Done 2026-12-02, ahead of D1.** Retire Documents (backend mixin, lib, types, tests; frontend `admin/documents`, `pdf`, `accountingPreparation`, their tests and the Playwright spec). A migration drops the document state. No mainnet deploy has ever happened, so there are no real issued invoices to archive; check that `.icp/data` is still empty before running it. | `mops check`, stable check, `npm test` |
| D4 | Docs and rules: README admin table, CLAUDE.md, `.claude/rules/frontend.md` | review |

## Order and size (rough)

1. A: Remohusen II login, about 2–3 days. It is independent and can run in parallel with B.
2. B: create bokonomi, about 5–7 days.
3. D: Remohusen instance and retiring Documents, about 1–2 days. It needs B, and does not
   need C.
4. C: move Axelkod, about 1–2 days plus the mainnet steps. It needs B and a successful dry run.

## Not changing

- Accounting's canister interfaces and state during B (move first, change later).
- Remohusen stays on the flat layout (`backend` + `frontend`), because no canisters are added
  to it.
- Mainnet is touched only in C and in the later production deploys, with approval each time.
