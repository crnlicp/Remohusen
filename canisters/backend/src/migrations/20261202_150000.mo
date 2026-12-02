import Map "mo:core/Map";
import Principal "mo:core/Principal";

// Admin login moves to Internet Identity: password credentials and sessions are
// dropped (the first admin is added by a controller with addAdmin), and the
// Documents section is retired (no mainnet deploy ever held real documents).
module {
  type AdminCredentials = { username : Text; salt : Blob; passwordHash : Blob };
  type Session = { username : Text; expiresAt : Int };
  type AuthState = {
    var admin : ?AdminCredentials;
    sessions : Map.Map<Text, Session>;
    var failedAttempts : Nat;
    var windowStart : Int;
    var lockedUntil : Int;
  };
  type L10n = { sv : Text; en : Text };
  type Brand = {
    legalName : Text; orgNumber : Text; address : Text; contact : Text;
    vatNumber : Text; fTax : Bool; paymentDetails : Text;
    header : L10n; footer : L10n; logoData : Text;
  };
  type Settings = {
    brand : Brand; invoicePrefix : Text; paymentDays : Nat; financialYearEnd : Text;
    vatRegistered : Text; employees : Text; partnerType : Text; accountingMethod : Text;
    vatPeriod : Text; archiveService : Text; privacyApproved : Bool;
  };
  type Line = {
    description : Text; quantityMilli : Nat; unitOre : Nat; discountBps : Nat;
    vatBps : Nat; category : Text; treatment : Text; exemptionReason : Text;
  };
  type Input = {
    kind : Text; language : Text; title : Text;
    customerName : Text; customerAddress : Text; customerVat : Text; customerType : Text;
    project : Text; issueDate : Text; supplyDate : Text; dueDate : Text;
    terms : Text; notes : Text; internalNotes : Text; lines : [Line]; sourceId : ?Nat;
    reverseChargeConfirmed : Bool; rotOre : Nat; rotConfirmed : Bool;
  };
  type Totals = { netOre : Nat; vatOre : Nat; grossOre : Nat; payableOre : Nat };
  type Event = { at : Int; action : Text; detail : Text };
  type Payment = { date : Text; amountOre : Nat; reference : Text };
  type Evidence = { archiveReference : Text; einvoiceReference : Text; acceptanceReference : Text };
  type Document = {
    id : Nat; revision : Nat; input : Input; brand : Brand; totals : Totals;
    number : Text; sourceNumber : Text; issuedAt : ?Int; createdAt : Int;
    pdfReady : Bool; pdfHash : Text; pdfChunks : Nat; shareHash : ?Text;
    payments : [Payment]; evidence : Evidence; events : [Event];
  };
  type StoredPdf = { chunks : [Blob]; size : Nat };
  type Share = { documentId : Nat; expiresAt : Int };
  type State = {
    var settings : ?Settings;
    records : Map.Map<Nat, Document>;
    files : Map.Map<Nat, StoredPdf>;
    shares : Map.Map<Text, Share>;
    var nextId : Nat;
    var nextNumber : Nat;
  };
  type OldActor = { auth : AuthState; documentState : State };
  type NewActor = { admins : Map.Map<Principal, Int> };

  public func migration(_ : OldActor) : NewActor {
    { admins = Map.empty() };
  };
};
