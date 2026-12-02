import { describe, expect, it, vi } from "vitest";

// api.ts builds the backend actor on import, which needs a deployed canister.
vi.mock("../app/lib/api", () => ({ backend: {}, unwrap: <T>(v: T) => v }));
const { validateImageUrl } = await import("../app/lib/images");

// Same cases as canisters/backend/test/validate.test.mo: admin feedback must match the canister.
describe("image URL validation mirrors the canister", () => {
  it.each(["https://example.com/a.jpg", "http://localhost:8000/a.jpg", "http://127.0.0.1/a.png", "  https://a.se/x.webp  "])(
    "accepts %s", (url) => expect(validateImageUrl(url)).toBeNull(),
  );
  it.each([
    ["", "Enter an image URL"],
    ["http://example.com/a.jpg", "URL must start with https://"],
    ["https://", "URL must start with https://"],
    ["javascript:alert(1)", "URL must start with https://"],
    ["http://localhost.evil.com/a.jpg", "URL must start with https://"],
    ["https://example.com/a b.jpg", "URL contains invalid characters"],
    ['https://example.com/"onerror=', "URL contains invalid characters"],
    [`https://${"a".repeat(2050)}`, "URL is too long"],
  ])("rejects %j", (url, error) => expect(validateImageUrl(url)).toBe(error));
});
