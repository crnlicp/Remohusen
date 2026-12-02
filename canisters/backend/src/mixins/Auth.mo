import Iter "mo:core/Iter";
import Map "mo:core/Map";
import Principal "mo:core/Principal";
import Result "mo:core/Result";
import Time "mo:core/Time";
import Types "../types";
import AuthLib "../lib/Auth";

mixin (admins : Types.Admins) {
  public shared query ({ caller }) func whoami() : async Types.Whoami {
    { principal = caller; isAdmin = AuthLib.isAdmin(admins, caller) };
  };

  public query func isAdminConfigured() : async Bool {
    admins.size() > 0;
  };

  public shared query ({ caller }) func listAdmins() : async Result.Result<[Types.AdminView], Text> {
    if (not AuthLib.canManageAdmins(admins, caller)) { return #err(AuthLib.unauthorized) };
    #ok(admins.entries().map(func((principal, addedAt)) = { principal; addedAt }).toArray());
  };

  /// Adds an admin. Callable by an admin, or by a controller (first admin, recovery).
  public shared ({ caller }) func addAdmin(p : Principal) : async Result.Result<(), Text> {
    if (not AuthLib.canManageAdmins(admins, caller)) { return #err(AuthLib.unauthorized) };
    if (p.isAnonymous()) { return #err "The anonymous principal cannot be an admin" };
    if (not admins.containsKey(p)) { admins.add(p, Time.now()) };
    #ok(());
  };

  public shared ({ caller }) func removeAdmin(p : Principal) : async Result.Result<(), Text> {
    if (not AuthLib.canManageAdmins(admins, caller)) { return #err(AuthLib.unauthorized) };
    if (not admins.containsKey(p)) { return #err "Not an admin" };
    if (admins.size() <= 1) { return #err "Cannot remove the last admin" };
    admins.remove(p);
    #ok(());
  };
};
