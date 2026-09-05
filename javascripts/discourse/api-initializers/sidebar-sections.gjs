import { tracked } from "@glimmer/tracking";
import { settings, themePrefix } from "virtual:theme";
import { ajax } from "discourse/lib/ajax";
import { apiInitializer } from "discourse/lib/api";
import getURL from "discourse/lib/get-url";
import { getReviewBadgeText } from "discourse/lib/sidebar/helpers/review-badge-helper";
import { i18n } from "discourse-i18n";

// Counts outside the link classes: core owns link instances, so subscriptions
// and fetches live here once and the classes read a tracked value.
class Count {
  @tracked value = 0;
}

// how often the assigned list may be re-fetched on navigation
const ASSIGNED_REFRESH_MS = 30_000;

// The cockpit's link sections, as core sidebar sections rather than blocks so
// they highlight, filter and carry counts exactly like core's own. They
// render in the main panel in registration order: quick actions (moved above
// the user's own sections in CSS), site, chat, staff. Each reads its objects
// setting once at boot; links keep core's display rules behind their setting
// toggles, and a section hides itself when no link is left.
export default apiInitializer((api) => {
  const siteSettings = api.container.lookup("service:site-settings");
  const currentUser = api.getCurrentUser();

  const configFor = (entries) =>
    entries.find((entry) => (entry.placement ?? "sidebar") === "sidebar");

  const badge = (count) => (count > 0 ? count.toString() : null);

  // Quick actions: the user's shortcuts under the new topic button. Headerless.
  const quick = currentUser && configFor(settings.quick_actions);
  if (quick) {
    const topicTrackingState = api.container.lookup(
      "service:topic-tracking-state"
    );
    const pmTracking = api.container.lookup("service:pm-topic-tracking-state");
    const appEvents = api.container.lookup("service:app-events");
    const drafts = new Count();
    drafts.value = currentUser.draft_count ?? 0;
    appEvents.on("user-drafts:changed", () => {
      drafts.value = currentUser.draft_count ?? 0;
    });

    api.addSidebarSection(
      (BaseCustomSidebarSection, BaseCustomSidebarSectionLink) => {
        class NewLink extends BaseCustomSidebarSectionLink {
          name = "discovery-new";
          route = "discovery.new";
          prefixType = "icon";
          prefixValue = "eye";
          text = i18n(themePrefix("quick_actions.new"));
          title = i18n(themePrefix("quick_actions.new"));

          // the tracking map is not tracked; messageCount ticks on change
          get badgeText() {
            topicTrackingState.messageCount;
            return badge(topicTrackingState.lookupCount({ type: "new" }));
          }
        }

        class MessagesLink extends BaseCustomSidebarSectionLink {
          name = "discovery-messages";
          route = "userPrivateMessages.user";
          model = currentUser;
          prefixType = "icon";
          prefixValue = "envelope";
          text = i18n(themePrefix("quick_actions.messages"));
          title = i18n(themePrefix("quick_actions.messages"));

          get badgeText() {
            return badge(
              pmTracking.lookupCount("new", { inboxFilter: "user" }) +
                pmTracking.lookupCount("unread", { inboxFilter: "user" })
            );
          }
        }

        class DraftsLink extends BaseCustomSidebarSectionLink {
          name = "discovery-drafts";
          route = "userActivity.drafts";
          model = currentUser;
          prefixType = "icon";
          prefixValue = "pencil";
          text = i18n(themePrefix("quick_actions.drafts"));
          title = i18n(themePrefix("quick_actions.drafts"));

          get badgeText() {
            return badge(drafts.value);
          }
        }

        class BookmarksLink extends BaseCustomSidebarSectionLink {
          name = "discovery-bookmarks";
          route = "userActivity.bookmarks";
          model = currentUser;
          prefixType = "icon";
          prefixValue = "bookmark";
          text = i18n(themePrefix("quick_actions.bookmarks"));
          title = i18n(themePrefix("quick_actions.bookmarks"));
        }

        return class QuickActionsSection extends BaseCustomSidebarSection {
          name = "discovery-quick-actions";
          hideSectionHeader = true;
          text = "";

          get links() {
            return [
              quick.show_new && new NewLink(),
              quick.show_messages &&
                currentUser.can_send_private_messages &&
                new MessagesLink(),
              quick.show_drafts && new DraftsLink(),
              quick.show_bookmarks && new BookmarksLink(),
            ].filter(Boolean);
          }

          get displaySection() {
            return this.links.length > 0;
          }
        };
      }
    );
  }

  // Site: topics, groups, users. For everyone, visitors included.
  const site = configFor(settings.site);
  if (site) {
    api.addSidebarSection(
      (BaseCustomSidebarSection, BaseCustomSidebarSectionLink) => {
        class TopicsLink extends BaseCustomSidebarSectionLink {
          name = "discovery-topics";
          route = "discovery.latest";
          prefixType = "icon";
          prefixValue = "list";
          text = i18n(themePrefix("site.topics"));
          title = i18n(themePrefix("site.topics"));
        }

        class GroupsLink extends BaseCustomSidebarSectionLink {
          name = "discovery-groups";
          route = "groups.index";
          prefixType = "icon";
          prefixValue = "user-group";
          text = i18n(themePrefix("site.groups"));
          title = i18n(themePrefix("site.groups"));
        }

        class UsersLink extends BaseCustomSidebarSectionLink {
          name = "discovery-users";
          route = "users";
          prefixType = "icon";
          prefixValue = "users";
          text = i18n(themePrefix("site.users"));
          title = i18n(themePrefix("site.users"));
        }

        return class SiteSection extends BaseCustomSidebarSection {
          name = "discovery-site";

          get text() {
            return site.title || i18n(themePrefix("site.title"));
          }

          get links() {
            return [
              site.show_topics && new TopicsLink(),
              site.show_groups &&
                siteSettings.enable_group_directory &&
                new GroupsLink(),
              site.show_users &&
                siteSettings.enable_user_directory &&
                new UsersLink(),
            ].filter(Boolean);
          }

          get displaySection() {
            return this.links.length > 0;
          }
        };
      }
    );
  }

  if (!currentUser) {
    return;
  }

  // Chat: channels and direct messages as links into full-page chat, with
  // unread counts. Replaces the panel switch button.
  const chat = api.container.lookup("service:chat");
  const chatConfig = configFor(settings.chat);
  if (siteSettings.chat_enabled && chat?.userCanChat && chatConfig) {
    const tracking = api.container.lookup(
      "service:chat-tracking-state-manager"
    );
    const channelsManager = api.container.lookup(
      "service:chat-channels-manager"
    );

    api.addSidebarSection(
      (BaseCustomSidebarSection, BaseCustomSidebarSectionLink) => {
        class ChannelsLink extends BaseCustomSidebarSectionLink {
          name = "discovery-chat-channels";
          route = "chat.channels";
          prefixType = "icon";
          prefixValue = "hashtag";
          text = i18n(themePrefix("chat.channels"));
          title = i18n(themePrefix("chat.channels"));

          get badgeText() {
            return badge(tracking.publicChannelUnreadCount());
          }
        }

        class DirectMessagesLink extends BaseCustomSidebarSectionLink {
          name = "discovery-chat-direct-messages";
          route = "chat.direct-messages";
          prefixType = "icon";
          prefixValue = "d-chat";
          text = i18n(themePrefix("chat.direct_messages"));
          title = i18n(themePrefix("chat.direct_messages"));

          get badgeText() {
            const count = (channelsManager.directMessageChannels ?? []).reduce(
              (sum, channel) => sum + (channel.tracking?.unreadCount ?? 0),
              0
            );
            return badge(count);
          }
        }

        return class ChatSection extends BaseCustomSidebarSection {
          name = "discovery-chat";

          get text() {
            return chatConfig.title || i18n(themePrefix("chat.title"));
          }

          get links() {
            return [
              chatConfig.show_channels && new ChannelsLink(),
              chatConfig.show_direct_messages &&
                chat.userCanAccessDirectMessages &&
                new DirectMessagesLink(),
            ].filter(Boolean);
          }

          get displaySection() {
            return this.links.length > 0;
          }
        };
      }
    );
  }

  // Staff: review, assigned, admin, invite.
  const staff = configFor(settings.staff);
  if (staff) {
    // open assignments: the plugin exposes no count, so the user's assigned
    // list is fetched once and refreshed on navigation, throttled
    const assigned = new Count();
    const canAssign =
      staff.show_assigned &&
      siteSettings.assign_enabled &&
      currentUser.can_assign;
    let assignedFetchedAt = 0;
    const refreshAssigned = async () => {
      if (!canAssign || Date.now() - assignedFetchedAt < ASSIGNED_REFRESH_MS) {
        return;
      }
      assignedFetchedAt = Date.now();
      try {
        const result = await ajax(
          `/topics/messages-assigned/${currentUser.username_lower}.json`
        );
        assigned.value = result?.topic_list?.topics?.length ?? 0;
      } catch {
        // keep the last known count
      }
    };
    refreshAssigned();
    api.onPageChange(refreshAssigned);

    api.addSidebarSection(
      (BaseCustomSidebarSection, BaseCustomSidebarSectionLink) => {
        class AssignedLink extends BaseCustomSidebarSectionLink {
          name = "discovery-assigned";
          href = getURL(`/u/${currentUser.username_lower}/activity/assigned`);
          prefixType = "icon";
          prefixValue = "user-plus";
          text = i18n(themePrefix("staff.assigned"));
          title = i18n(themePrefix("staff.assigned"));

          get badgeText() {
            return badge(assigned.value);
          }
        }

        class ReviewLink extends BaseCustomSidebarSectionLink {
          name = "discovery-review";
          route = "review";
          prefixType = "icon";
          prefixValue = "flag";
          text = i18n(themePrefix("staff.review"));
          title = i18n(themePrefix("staff.review"));

          get badgeText() {
            return getReviewBadgeText(currentUser);
          }
        }

        class AdminLink extends BaseCustomSidebarSectionLink {
          name = "discovery-admin";
          route = "admin";
          prefixType = "icon";
          prefixValue = "wrench";
          text = i18n(themePrefix("staff.admin"));
          title = i18n(themePrefix("staff.admin"));
        }

        class InviteLink extends BaseCustomSidebarSectionLink {
          name = "discovery-invite";
          route = "new-invite";
          prefixType = "icon";
          prefixValue = "paper-plane";
          text = i18n(themePrefix("staff.invite"));
          title = i18n(themePrefix("staff.invite"));
        }

        return class StaffSection extends BaseCustomSidebarSection {
          name = "discovery-staff";

          get text() {
            return staff.title || i18n(themePrefix("staff.title"));
          }

          get links() {
            return [
              staff.show_review && currentUser.can_review && new ReviewLink(),
              canAssign && new AssignedLink(),
              staff.show_admin && currentUser.staff && new AdminLink(),
              staff.show_invite &&
                currentUser.can_invite_to_forum &&
                new InviteLink(),
            ].filter(Boolean);
          }

          get displaySection() {
            return this.links.length > 0;
          }
        };
      }
    );
  }
});
