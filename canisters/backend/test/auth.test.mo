import Map "mo:core/Map";
import Principal "mo:core/Principal";
import Auth "../src/lib/Auth";
import Types "../src/types";

let admin = Principal.fromText("aaaaa-aa");
let other = Principal.fromText("2vxsx-fae");
let user = Principal.fromText("rdmx6-jaaaa-aaaaa-aaadq-cai");
let admins : Types.Admins = Map.empty();

assert not Auth.isAdmin(admins, user);
admins.add(user, 0);
assert Auth.isAdmin(admins, user);
assert not Auth.isAdmin(admins, admin);

// The anonymous principal is never an admin, even if it ends up in the set.
admins.add(other, 0);
assert other.isAnonymous();
assert not Auth.isAdmin(admins, other);
assert not Auth.canManageAdmins(admins, other);

// Admins may manage admins; non-admin non-controllers may not.
assert Auth.canManageAdmins(admins, user);
assert not Auth.canManageAdmins(admins, admin);
