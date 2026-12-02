import Map "mo:core/Map";
import Iter "mo:core/Iter";
import Result "mo:core/Result";
import Time "mo:core/Time";
import Types "../types";
import AuthLib "../lib/Auth";
import MessagesLib "../lib/Messages";

mixin (
  admins : Types.Admins,
  content : Types.ContentState,
  imageState : Types.ImageState,
  messageState : Types.MessageState,
) {
  public shared query ({ caller }) func adminDashboard() : async Result.Result<Types.DashboardStats, Text> {
    if (not AuthLib.isAdmin(admins, caller)) { return #err(AuthLib.unauthorized) };
    #ok {
      slides = content.slides.size();
      services = content.services.size();
      projects = content.projects.size();
      testimonials = content.testimonials.size();
      news = content.news.size();
      publishedNews = content.news.values().filter(func p = p.published).size();
      images = imageState.images.size();
      messages = messageState.messages.size();
      unreadMessages = messageState.unreadCount();
    };
  };
};
