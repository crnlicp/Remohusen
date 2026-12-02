import { execFileSync } from "node:child_process";

// The gateway port is not fixed (first free port from 8000), so ask the running network.
export function localNetwork(): { gatewayUrl: URL; rootKey: string } {
  const status = JSON.parse(execFileSync("icp", ["network", "status", "--json"], { encoding: "utf8" }));
  return { gatewayUrl: new URL(status.gateway_url), rootKey: status.root_key };
}
