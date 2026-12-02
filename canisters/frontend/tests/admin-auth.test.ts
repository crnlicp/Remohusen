import { beforeEach, describe, expect, it, vi } from "vitest";

// The admin calls the canister only through the actor bound to the signed-in identity.
const whoami = vi.fn();
const createBackend = vi.fn(() => ({ whoami, adminGetContent: vi.fn(async () => ({ __kind__: "ok", ok: {} })) }));
vi.mock("../app/lib/api", () => ({ ApiError: class extends Error {}, unwrap: <T>(r: { ok: T }) => r.ok, createBackend, backend: {} }));
const state = { authenticated: false };
vi.mock("@icp-sdk/auth/client", () => ({
  AuthClient: class {
    isAuthenticated = () => state.authenticated;
    getIdentity = async () => ({});
    subscribe = () => () => {};
    signIn = async () => { state.authenticated = true; };
    signOut = async () => { state.authenticated = false; };
  },
}));

describe("admin sign-in", () => {
  beforeEach(() => { state.authenticated = false; whoami.mockReset(); });

  it("checks the caller with whoami and only exposes the actor to admins", async () => {
    const { resolveAdmin } = await import("../app/admin/auth");
    expect(await resolveAdmin()).toEqual({ status: "signed-out", principal: null, api: null });
    state.authenticated = true;
    whoami.mockResolvedValue({ isAdmin: false, principal: { toText: () => "abc-def" } });
    expect(await resolveAdmin()).toMatchObject({ status: "denied", principal: "abc-def", api: null });
    whoami.mockResolvedValue({ isAdmin: true, principal: { toText: () => "abc-def" } });
    const admin = await resolveAdmin();
    expect(admin.status).toBe("admin");
    expect(admin.api).not.toBeNull();
  });
});
