import Map "mo:core/Map";
import Text "mo:core/Text";
import Messages "../src/lib/Messages";
import Types "../src/types";

let state : Types.MessageState = {
  messages = Map.empty<Nat, Types.Message>();
  var nextId = 1;
  var windowStart = 0;
  var windowCount = 0;
};
let valid : Types.MessageInput = {
  name = "Anna"; email = "anna@example.se"; phone = ""; subject = "Kök"; body = "Hej!";
};
let t0 : Int = 1_000_000_000_000;

assert Messages.submit(state, valid, t0) == #ok 1;
assert Messages.submit(state, { valid with email = "not-an-email" }, t0) == #err "Invalid email address";
assert Messages.submit(state, { valid with email = "a b@c.se" }, t0) == #err "Invalid email address";
assert Messages.submit(state, { valid with name = " " }, t0) == #err "Name is required";
assert Messages.submit(state, { valid with body = "" }, t0) == #err "Message is required";
assert Messages.submit(state, valid, t0 + 1) == #ok 2;

let newest = Messages.listNewestFirst(state);
assert newest.size() == 2 and newest[0].id == 2;
assert Messages.unreadCount(state) == 2;

// Rate limit: 30 per 10-minute window, then reset by a new window
while (state.windowCount < 30) { ignore Messages.submit(state, valid, t0) };
switch (Messages.submit(state, valid, t0)) {
  case (#err e) assert e.startsWith(#text "Too many messages");
  case (#ok _) assert false;
};
assert (switch (Messages.submit(state, valid, t0 + 600_000_000_001)) { case (#ok _) true; case (#err _) false });
assert state.windowCount == 1;
