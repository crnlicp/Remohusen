import Map "mo:core/Map";
import Nat "mo:core/Nat";
import Result "mo:core/Result";
import Time "mo:core/Time";
import Types "../types";
import AuthLib "../lib/Auth";
import ImagesLib "../lib/Images";

mixin (admins : Types.Admins, imageState : Types.ImageState) {
  public query func getImageInfo(id : Nat) : async ?Types.ImageInfo {
    switch (imageState.images.get(id)) {
      case (?img) ?img.toInfo();
      case null null;
    };
  };

  public query func getImageChunk(id : Nat, index : Nat) : async ?Blob {
    switch (imageState.images.get(id)) {
      case (?img) { if (index < img.chunks.size()) ?img.chunks[index] else null };
      case null null;
    };
  };

  public shared ({ caller }) func adminBeginUpload(name : Text, mime : Text, size : Nat) : async Result.Result<Nat, Text> {
    let now = Time.now();
    if (not AuthLib.isAdmin(admins, caller)) { return #err(AuthLib.unauthorized) };
    imageState.begin(name, mime, size, now);
  };

  public shared ({ caller }) func adminUploadChunk(uploadId : Nat, index : Nat, data : Blob) : async Result.Result<(), Text> {
    if (not AuthLib.isAdmin(admins, caller)) { return #err(AuthLib.unauthorized) };
    imageState.addChunk(uploadId, index, data);
  };

  public shared ({ caller }) func adminFinishUpload(uploadId : Nat) : async Result.Result<Types.ImageInfo, Text> {
    let now = Time.now();
    if (not AuthLib.isAdmin(admins, caller)) { return #err(AuthLib.unauthorized) };
    imageState.finish(uploadId, now);
  };

  public shared query ({ caller }) func adminListImages() : async Result.Result<[Types.ImageInfo], Text> {
    if (not AuthLib.isAdmin(admins, caller)) { return #err(AuthLib.unauthorized) };
    #ok(imageState.list());
  };

  public shared ({ caller }) func adminDeleteImage(id : Nat) : async Result.Result<(), Text> {
    if (not AuthLib.isAdmin(admins, caller)) { return #err(AuthLib.unauthorized) };
    if (not imageState.images.containsKey(id)) { return #err "Image not found" };
    imageState.images.remove(id);
    #ok(());
  };
};
