import Map "mo:core/Map";
import V "../src/lib/Validate";
import Types "../src/types";

assert V.textMax("abc", 3, "F") == null;
assert V.textMax("abcd", 3, "F") != null;
assert V.textRequired("   ", 10, "F") == ?"F is required";
assert V.textRequired("x", 10, "F") == null;
assert V.l10nRequired({ sv = ""; en = "Hello" }, 10, "Title") == ?"Title (sv) is required";
assert V.l10nRequired({ sv = "Hej"; en = "" }, 10, "Title") == null;
assert V.l10nMax({ sv = "ok"; en = "too long" }, 3, "T") == ?"T (en) is too long (max 3 characters)";

assert V.isValidImageUrl("https://example.com/a.jpg");
assert V.isValidImageUrl("http://localhost:8000/a.jpg");
assert not V.isValidImageUrl("http://example.com/a.jpg");
assert not V.isValidImageUrl("https://");
assert not V.isValidImageUrl("https://example.com/a b.jpg");
assert not V.isValidImageUrl("https://example.com/\"onerror=");
assert not V.isValidImageUrl("javascript:alert(1)");
assert not V.isValidImageUrl("");

let images = Map.empty<Nat, Types.StoredImage>();
assert V.imageRef(#url "https://example.com/a.jpg", images) == null;
assert V.imageRef(#stored 7, images) == ?"Uploaded image #7 does not exist";
assert V.optImageRef(null, images) == null;
assert V.imageRefs([#url "https://a.se/x.png", #url "ftp://a"], images) != null;

assert V.verificationCode("abc-123_=.", "Code") == null;
assert V.verificationCode("<meta>", "Code") == ?"Code contains invalid characters";

assert V.first([null, ?"a", ?"b"]) == ?"a";
assert V.first([null, null]) == null;
