import { createContext, useCallback, useContext, useEffect, useMemo, useRef, useState, type ReactNode } from "react";
import { AuthClient } from "@icp-sdk/auth/client";
import type { Backend } from "../bindings/backend";
import { ApiError, createBackend, unwrap, type AdminContent } from "../lib/api";

// Mainnet Internet Identity (https://id.ai); the local network trusts its delegations too.
const authClient = new AuthClient();

export type AdminStatus = "checking" | "signed-out" | "denied" | "admin";

interface AdminState {
  status: AdminStatus;
  /** The signed-in principal (also shown when access is denied, to hand to a controller). */
  principal: string | null;
  signIn: () => Promise<void>;
  logout: () => Promise<void>;
  /** Runs a call as the signed-in admin; signs out locally if the canister rejects the caller. */
  call: <T>(fn: (api: Backend) => Promise<T>) => Promise<T>;
  content: AdminContent | null;
  reloadContent: () => Promise<void>;
}

/** Who is signed in, and an actor bound to them only when the canister confirms they are an admin. */
export async function resolveAdmin(): Promise<{ status: Exclude<AdminStatus, "checking">; principal: string | null; api: Backend | null }> {
  if (!authClient.isAuthenticated()) return { status: "signed-out", principal: null, api: null };
  const api = createBackend(await authClient.getIdentity());
  const me = await api.whoami();
  return { status: me.isAdmin ? "admin" : "denied", principal: me.principal.toText(), api: me.isAdmin ? api : null };
}

const AdminContext = createContext<AdminState | null>(null);

const isAuthError = (e: unknown) => e instanceof ApiError && /unauthori[sz]ed/i.test(e.message);

export function AdminProvider({ children }: { children: ReactNode }) {
  const [status, setStatus] = useState<AdminStatus>("checking");
  const [principal, setPrincipal] = useState<string | null>(null);
  const [content, setContent] = useState<AdminContent | null>(null);
  const apiRef = useRef<Backend | null>(null);

  const refresh = useCallback(async () => {
    try {
      const next = await resolveAdmin();
      apiRef.current = next.api;
      setPrincipal(next.principal);
      if (next.status !== "admin") setContent(null);
      setStatus(next.status);
    } catch (e) {
      console.error("Sign-in check failed:", e);
      apiRef.current = null;
      setStatus("signed-out");
    }
  }, []);

  useEffect(() => {
    void refresh();
    // Fires on sign-in/out and session expiry, also from other tabs.
    const unsubscribe = authClient.subscribe(() => void refresh());
    return () => unsubscribe();
  }, [refresh]);

  const signIn = useCallback(async () => {
    await authClient.signIn();
    await refresh();
  }, [refresh]);

  const logout = useCallback(async () => {
    await authClient.signOut();
    await refresh();
  }, [refresh]);

  const call = useCallback(
    async <T,>(fn: (api: Backend) => Promise<T>): Promise<T> => {
      const api = apiRef.current;
      if (!api) throw new ApiError("Unauthorized: sign in with an admin Internet Identity");
      try {
        return await fn(api);
      } catch (e) {
        if (isAuthError(e)) void refresh();
        throw e;
      }
    },
    [refresh],
  );

  const reloadContent = useCallback(async () => {
    setContent(await call(async (api) => unwrap(await api.adminGetContent())));
  }, [call]);

  useEffect(() => {
    if (status === "admin") void reloadContent().catch(console.error);
  }, [status, reloadContent]);

  const value = useMemo<AdminState>(
    () => ({ status, principal, signIn, logout, call, content, reloadContent }),
    [status, principal, signIn, logout, call, content, reloadContent],
  );

  return <AdminContext.Provider value={value}>{children}</AdminContext.Provider>;
}

export function useAdmin(): AdminState {
  const ctx = useContext(AdminContext);
  if (!ctx) throw new Error("useAdmin must be used inside AdminProvider");
  return ctx;
}
