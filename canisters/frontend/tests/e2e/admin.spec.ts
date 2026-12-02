import { test, expect } from "@playwright/test";
import { localNetwork } from "../network";

// Runs against the locally deployed frontend: `npm run deploy:local`, then E2E_LOCAL=1.
test.skip(!process.env.E2E_LOCAL, "Set E2E_LOCAL=1 with the site deployed on the local network");
const origin = () => `http://frontend.local.localhost:${localNetwork().gatewayUrl.port}`;

test("admin asks for Internet Identity and offers no password login", async ({ page }) => {
  await page.goto(`${origin()}/admin`);
  await expect(page.getByRole("button", { name: /Internet Identity/ })).toBeVisible();
  await expect(page.locator('input[type="password"]')).toHaveCount(0);
});
