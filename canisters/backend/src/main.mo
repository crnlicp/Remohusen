import Types "types";
import AuthMixin "mixins/Auth";
import ImagesMixin "mixins/Images";
import ContentMixin "mixins/Content";
import MessagesMixin "mixins/Messages";
import DashboardMixin "mixins/Dashboard";

actor {
  let admins : Types.Admins;
  let content : Types.ContentState;
  let imageState : Types.ImageState;
  let messageState : Types.MessageState;
  let seoState : Types.SeoState;

  include AuthMixin(admins);
  include ImagesMixin(admins, imageState);
  include ContentMixin(admins, content, imageState, seoState);
  include MessagesMixin(admins, messageState);
  include DashboardMixin(admins, content, imageState, messageState);
};
